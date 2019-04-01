# Pipelines for merge requests

> [Introduced](https://gitlab.com/gitlab-org/gitlab-ce/issues/15310) in GitLab 11.6.

Usually, when you create a new merge request, a pipeline runs with the
new change and checks if it's qualified to be merged into a target branch. This
pipeline should contain whatever is necessary for validating the new changes.
For example, unit tests, lint checks, and [Review Apps](../review_apps/index.md)
are often used in this cycle.

With pipelines for merge requests, you can design a specific pipeline structure
for when you are running a pipeline in the context of a merge request. This
could be either adding or removing steps in this context, to make sure that
your pipelines are as efficient as possible.

## Configuring pipelines for merge requests

To configure pipelines for merge requests, add the `only: merge_requests` parameter to
the jobs that you want to run only for merge requests.

Then, when developers create or update merge requests, a pipeline runs
every time a commit is pushed to GitLab.

NOTE: **Note**:
If you use this feature with [merge when pipeline succeeds](../../user/project/merge_requests/merge_when_pipeline_succeeds.md),
pipelines for merge requests take precedence over the other regular pipelines.

For example, consider the following [`.gitlab-ci.yml`](../yaml/README.md):

```yaml
build:
  stage: build
  script: ./build
  only:
  - master

test:
  stage: test
  script: ./test
  only:
  - merge_requests

deploy:
  stage: deploy
  script: ./deploy
  only:
  - master
```

After the merge request is updated with new commits:

- GitLab detects that changes have occurred and creates a new pipeline for the merge request.
- The pipeline fetches the latest code from the source branch and run tests against it.

In the above example, the pipeline contains only a `test` job.
Since the `build` and `deploy` jobs don't have the `only: merge_requests` parameter,
they will not run in the context of the merge request.

Pipelines tagged with the **detached** badge indicate that they were triggered
when a merge request was created or updated. For example:

![Merge request page](img/merge_request.png)

## Run pipeline on merged code before merging **[PREMIUM]**

> [Introduced](https://gitlab.com/gitlab-org/gitlab-ee/issues/7380) in GitLab 11.10.

It's possible for your source and target branches to diverge, which can result
in the scenario that the source branch was green, the target branch was green,
but the combined output fails. By having your merge request pipeline automatically
create a new ref that contains the merge result of the source and target branch 
(then running a pipeline on that ref), we can better test that the combined result
is also valid.

As of 11.10 we modified pipelines for merge requests so they can run by default
on this merged result: where the source and target branches are combined into a
new ref and a pipeline is run that validates the result prior to merging.

![Merge request pipeline as the head pipeline](img/merge_request_pipeline.png)

(*Screenshot of a pipeline which ran on a merge ref*)

There are some cases where creating a combined ref is not possible or not wanted;
in these scenarios (for example, a source branch that has conflicts with the target,
or a MR that is still in WIP status.) In this case it fallbacks to a "detached" state
and runs on the source branch ref - just like it works today for normal pipelines.

Being in this detached state serves as a warning that you are working in a situation
where you may eventually have merge problems, and helps highlight that you should
get out of WIP status or resolve your merge conflicts as soon as reasonable.

### How to enable this feature

This feature is an optional behavior that can be turned on at the project level.
It is **off** by default until we have better contention handling (See https://gitlab.com/gitlab-org/gitlab-ee/issues/9186).

1. Visit **Settings > General > Merge requests**
1. Check **Merge pipelines will try to validate the post-merge result prior to merging** checkbox
1. Click **Save changes** button

![Merge request pipeline config](img/merge_request_pipeline_config.png)

(*Screenshot of the checkbox*)

### Limitations

- This feature requires [GitLab-Runner](https://gitlab.com/gitlab-org/gitlab-runner) 11.9+
- This feature requires [Gitaly](https://gitlab.com/gitlab-org/gitaly) 1.21.0+
- If, after the merge request pipeline succeeds, the target branch has moved forward, then the result of the pipeline is stale and must be retried. In busy repos this can become a problem because you're nearly guaranteed that the target branch will have moved ahead. This is subject to change which is [planned](https://gitlab.com/gitlab-org/gitlab-ee/issues/9186) in one of the future iterations.
- Forking/cross-repo workflows are not supported, currently. This is subject to change which is issued in https://gitlab.com/gitlab-org/gitlab-ee/issues/9713.
- This feature is not available for [fast forward merges](https://docs.gitlab.com/ee/user/project/merge_requests/fast_forward_merge.html) yet. This is subject to change which is issued in https://gitlab.com/gitlab-org/gitlab-ce/issues/58226.

## Excluding certain jobs

The behavior of the `only: merge_requests` parameter is such that _only_ jobs with
that parameter are run in the context of a merge request; no other jobs will be run.

However, you may want to reverse this behavior, having all of your jobs to run _except_
for one or two.

Consider the following pipeline, with jobs `A`, `B`, and `C`. Imagine you want:

- All pipelines to always run `A` and `B`.
- `C` to run only for merge requests.

To achieve this, you can configure your `.gitlab-ci.yml` file as follows:

``` yaml
.only-default: &only-default
  only:
    - master
    - merge_requests
    - tags

A:
  <<: *only-default
  script:
    - ...

B:
  <<: *only-default
  script:
    - ...

C:
  script:
    - ...
  only:
    - merge_requests
```

Therefore:

- Since `A` and `B` are getting the `only:` rule to execute in all cases, they will always run.
- Since `C` specifies that it should only run for merge requests, it will not run for any pipeline
  except a merge request pipeline.

As you can see, this will help you avoid a lot of boilerplate where you'd need
to add that `only:` rule to all of your jobs in order to make them always run. You
can use this for scenarios like having only pipelines with merge requests get a
Review App set up, helping to save resources.

## Important notes about merge requests from forked projects

Note that the current behavior is subject to change. In the usual contribution
flow, external contributors follow the following steps:

1. Fork a parent project.
1. Create a merge request from the forked project that targets the `master` branch
   in the parent project.
1. A pipeline runs on the merge request.
1. A maintainer from the parent project checks the pipeline result, and merge
   into a target branch if the latest pipeline has passed.

Currently, those pipelines are created in a **forked** project, not in the
parent project. This means you cannot completely trust the pipeline result,
because, technically, external contributors can disguise their pipeline results
by tweaking their GitLab Runner in the forked project.

There are multiple reasons about why GitLab doesn't allow those pipelines to be
created in the parent project, but one of the biggest reasons is security concern.
External users could steal secret variables from the parent project by modifying
`.gitlab-ci.yml`, which could be some sort of credentials. This should not happen.

We're discussing a secure solution of running pipelines for merge requests
that submitted from forked projects,
see [the issue about the permission extension](https://gitlab.com/gitlab-org/gitlab-ce/issues/23902).
