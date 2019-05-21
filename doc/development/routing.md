# Routing

GitLab backend is written primarily with Rails so it uses Rails routing.
Beside Rails best practices there are few rules unique to GitLab application. 
Because both project and group routes contain wildcard character, the routing 
becomes quite complex. To make it easier to maintain and less error-prone, we 
introduced the `/-/` scope. The purpose of it is to separate group or project paths
from the rest of the routes. Also it helps to reduce the amount of [reserved names](../user/reserved_names.md).

## Group routes

Every group route must be under the `/-/` scope. 

Examples:

    gitlab-org/-/edit
    gitlab-org/-/activity
    gitlab-org/-/security/dashboard
    gitlab-org/serverless/-/activity

To achieve that, use the `scope '-'` method.

## Project routes

Every project route must be under the `/-/` scope. Except cases when git client or other
software requires us to have it different.

Examples:

    gitlab-org/gitlab-ce/-/activity
    gitlab-org/gitlab-ce/-/jobs/123
    gitlab-org/gitlab-ce/-/settings/repository
    gitlab-org/serverless/runtimes/-/settings/repository

Currently only part of project routes are places under the `/-/` scope.
You can help us by migrating more of it. The recommended process is next:

* Modify existing routes by adding `-` scope.
* Add redirect for legacy routes by using `Gitlab::Routing.redirect_legacy_paths`
* Create a technical debt issue to remove deprecated routes in later releases.

See [this merge request](https://gitlab.com/gitlab-org/gitlab-ce/merge_requests/28435) as an example.
