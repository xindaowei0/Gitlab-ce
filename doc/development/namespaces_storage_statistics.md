# Database case study: Namespaces storage statistics

## Introduction

On [Storage and limits management for groups](https://gitlab.com/groups/gitlab-org/-/epics/886), we want to facilitate a method for easily viewing the amount of storage consumed by a group and allow an easy management.

## Proposal

1. Create a new ActiveRecord model to hold the namespaces statistics in aggregated form (only for root namespaces).
2. Update the statistics in this model.

## Problem

In GitLab, we update the project storage statistics through a [callback](https://gitlab.com/gitlab-org/gitlab-ce/issues/62488) every time the project is saved.

The summary of those statistics per namespace is then retrieved by `Namespaces#with_statistics` scope. Analyzing this query we noticed that:

* It takes up to `1.2` seconds for namespaces with over 15k projects.
* We can't analyze it with [ChatOps], as it timeouts.

On the other side, the pattern that is currently used to update the project statistics (the callback) doesn't scale well. It's is currently the one [database query on production](https://gitlab.com/gitlab-org/gitlab-ce/issues/62488) that takes the most time overall

Because of all of the above, we can't use the same pattern to storage and update the namespaces statistics, as namespaces is one of the largest tables on GitLab.com, we need to find a performant and alternate way for this.

## Attempts

Several attemps were made to update the statistics in the new model in a performant way and without impact production.

### Attempt A: PostgreSQL materialized view

A refresh strategy based on project routes:

```sql
SELECT split_part("rs".path, '/', 1) as root_path,
        COALESCE(SUM(ps.storage_size), 0) AS storage_size,
        COALESCE(SUM(ps.repository_size), 0) AS repository_size,
        COALESCE(SUM(ps.wiki_size), 0) AS wiki_size,
        COALESCE(SUM(ps.lfs_objects_size), 0) AS lfs_objects_size,
        COALESCE(SUM(ps.build_artifacts_size), 0) AS build_artifacts_size,
        COALESCE(SUM(ps.packages_size), 0) AS packages_size
FROM "projects"
    INNER JOIN routes rs ON rs.source_id = projects.id AND rs.source_type = 'Project'
    INNER JOIN project_statistics ps ON ps.project_id  = projects.id
GROUP BY root_path
```

And then to be updated with through a [materialized view](https://www.postgresql.org/docs/9.6/rules-materializedviews.html)

Downside: `db/schema.rb` does not support views at the moment.

### Attempt B: An update through a CTE

Similar to the first attempt, but using a [CTE](https://www.postgresql.org/docs/9.1/queries-with.html)

```sql
WITH refresh AS (
    SELECT split_part("rs".path, '/', 1) as root_path,
        COALESCE(SUM(ps.storage_size), 0) AS storage_size,
        COALESCE(SUM(ps.repository_size), 0) AS repository_size,
        COALESCE(SUM(ps.wiki_size), 0) AS wiki_size,
        COALESCE(SUM(ps.lfs_objects_size), 0) AS lfs_objects_size,
        COALESCE(SUM(ps.build_artifacts_size), 0) AS build_artifacts_size,
        COALESCE(SUM(ps.packages_size), 0) AS packages_size
FROM "projects"
    INNER JOIN routes rs ON rs.source_id = projects.id AND rs.source_type = 'Project'
    INNER JOIN project_statistics ps ON ps.project_id  = projects.id
GROUP BY root_path)
UPDATE namespace_storage_statistics
SET storage_size = refresh.storage_size,
    repository_size = refresh.repository_size,
    wiki_size = refresh.wiki_size,
    lfs_objects_size = refresh.lfs_objects_size,
    build_artifacts_size = refresh.build_artifacts_size,
    packages_size  = refresh.packages_size
FROM refresh
    INNER JOIN routes rs ON rs.path = refresh.root_path AND rs.source_type = 'Namespace'
WHERE namespace_storage_statistics.namespace_id = rs.source_id
```

Downside: CTE works only for PostgreSQL as MYSQL has no support for this. At the moment MySQL was still supported.

### Attempt C: Tag the root namespace and its child namespaces

Whenever a namespace is created without a parent, tag it with the root namespace ID:

| id | root_id | parent_id
|:---|:--------|:----------
| 1  | 1       | NULL
| 2  | 1       | 1
| 3  | 1       | 2

The benefit of this approach is that aggregating becomes much easier, as we don't have to deal with route paths, it'd be something simple like:

```SQL
SELECT COUNT(...)
FROM projects
WHERE namespace_id IN (
  SELECT id
  FROM namespaces
  WHERE root_id = X
)
```

 The downside is that we'd have to first migrate all namespaces, which would end up updating all rows in namespaces once it finishes.

Downside:

* We'd have to migrate all namespaces by adding and filling a new column. Because of the size of the table, time will not be great: Approximately `153h` - https://gitlab.com/gitlab-org/gitlab-ce/merge_requests/29772
* Background migration has to be shipped one release before, delaying the functionality by another milestone.

### Attempt D (final): Update the storage statistics in async way

We keep using the incremental statistics updates we currently already have, but we update the namespaces statistics with sidekiq jobs with the following pattern:

1. Create a second table (`namespace_aggregation_schedules`) with two columns `id` and `namespace_id`.
1. Whenever the statistics of a project changes, insert a row into `namespace_aggregation_schedules`
   - We don't insert a new row if there's already one related to the namespace.
   - Keeping in mind the length of the transaction that involves updating `project_statistics`(https://gitlab.com/gitlab-org/gitlab-ce/issues/62488), the insertion should be done in a different transaction and through a Sidekiq Job.
1. After inserting the row, we schedule a new worker `1.5` hours into the future.
1. This job will:
   - Update the root namespace storage statistics by querying all the namespaces through a service.
   - Delete the related `namespace_aggregation_schedules` after the update
1. Another Sidekiq job is also included to traverse any remaining rows on `namespace_aggregation_schedules` and schedule jobs for every pending row
   - This job is scheduled with cron to run every night.

Benefits:

* It'd work for PostgreSQL and MySQL
* Queries will not interfer with the project statistics transactions
* No background migration required

## Conclusion

- Updating the storage statistics in asynchronous way was the less problematic way of aggregating the namespaces
data
- Merge Request with the implementation: https://gitlab.com/gitlab-org/gitlab-ce/merge_requests/28996
- Performance of the namespace storage statistics was measured on https://gitlab.com/gitlab-org/gitlab-ce/issues/64092
  - No problem has been reported so far.

