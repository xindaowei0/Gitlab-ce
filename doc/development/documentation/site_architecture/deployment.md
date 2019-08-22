# GitLab Docs deployment process

We use [GitLab Pages](../../../user/project/pages/index.md) to build and host
the docs website, see [`.gitlab-ci.yml`](/.gitlab-ci.yml) for more information.

We also use [scheduled pipelines](https://docs.gitlab.com/ee/user/project/pipelines/schedules.html)
to build the site once an hour.

By default, we pull from the master branch of [all the projects](#projects-we-pull-from).
