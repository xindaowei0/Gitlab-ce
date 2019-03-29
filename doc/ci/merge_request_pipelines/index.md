# Pipelines for merge requests

> [Introduced](https://gitlab.com/gitlab-org/gitlab-ce/issues/15310) in GitLab 11.6.

Usually, when you create a new merge request, a pipeline runs on the
new change and checks if it's qualified to be merged into a target branch. This
pipeline should contain only necessary jobs for checking the new changes.
For example, unit tests, lint checks, and [Review Apps](../review_apps/index.md)
are often used in this cycle.

With pipelines for merge requests, you can design a specific pipeline structure
for merge requests.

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

In the above example, the pipeline contains only `test` job.
Since the `build` and `deploy` job doesn't have the `only: merge_requests` parameter,
deployment jobs will not happen in the merge request.

Pipelines tagged with the **detached** badge indicate that they were triggered
when a merge request was created or updated. For example:

![Merge request page](img/merge_request.png)

## Run pipeline on merged code before merging **[PREMIUM]**

> [Introduced](https://gitlab.com/gitlab-org/gitlab-ee/issues/7380) in GitLab 11.10.

Teams need to keep master "green". It's a huge pain when someone merges a MR that
breaks master because they didn't know of some conflict and their MR's pipeline was green.
It's great that master has its own pipeline with tests so it won't accidentally
deploy a broken codebase, but it sucks that master is left broken, and any MR based
on master will now fail as well.

In order to keep master green, we can run a pipeline on the state that master
would be in after the merge - by combining the source and target branch into a new ref,
then running a pipeline on that ref, we can better test that the combined result is also valid
(at least moreso than if we test only the source branch.) To achieve this,
we introduced this feature that pipelines for merge requests now always run by default
on the merged result: where the source and target branches are combined into a new ref
and a pipeline is run that validates the result prior to merging.

![Merge request pipeline as the head pipeline](img/merge_request_pipeline.png)

(*Here is the screenshot of a pipeline which ran on a merge ref*)

There are some cases where creating a combined ref is not possible or not wanted;
in these scenarios (for example, a source branch that has conflicts with the target, or a MR that is still in WIP status)
we fallback to a "detached" state and run on the source branch ref - just like it works as well as a normal branch pipeline does.
Being in this detached state serves as a warning that you are working in a situation
where you may eventually have merge problems, and helps highlight that you should
get out of WIP status or resolve your merge conflicts as soon as reasonable.

### How to enable this feature

This feature is an optional behavior that can be turned on at the project level.
It is **off** by default for merge request pipelines until we have better contention handling (see next bullet).

1. Visit **Settings > General > Merge requests**
1. Check **Merge pipelines will try to validate the post-merge result prior to merging** checkbox
1. Click **Save changes** button

![Merge request pipeline config](img/merge_request_pipeline_config.png)

### Simultaneous competing merges

- If, after the merge request pipeline succeeds, the target branch has moved forward, then the ref is no longer valid and must be retried. In busy repos this can become a problem because you're nearly guaranteed that the target branch will have moved ahead. For how we're solving this problem in subsequent iterations, see #9186 and gitlab-ce#57581. We are not going to try to auto-cancel these pipelines that will be unable to merge because there is still valuable information in knowing if the pipeline would have failed for other reasons.
- Merge request pipelines will run in the context of the ref; this means that only: target-branch type rule sets in the .gitlab-ci.yml will not be engaged. This is the safer behavior because if there are, for example, destructive actions performed via a production deployment on only: master then these will not be run. For complex behaviors, the implementer will need to be thoughtful about how they write their only/except rules to get the behavior they are looking for.
- Forking/cross-repo workflows are not supported in the MVC. See #9713 for how we will add these later. This would expand the scope considerably because of security reasons. We do though take it into account for the current implementation as to avoid having to rewrite this feature in the future in order to support that.

### Limitations

- This feature requires [GitLab-Runner](https://gitlab.com/gitlab-org/gitlab-runner) 11.9+
- This feature requires [Gitaly](https://gitlab.com/gitlab-org/gitaly) 1.21.0+
- This feature is not available for [fast forward merges](https://docs.gitlab.com/ee/user/project/merge_requests/fast_forward_merge.html) yet. Follow https://gitlab.com/gitlab-org/gitlab-ce/issues/58226 for updates.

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
