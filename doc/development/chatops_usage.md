# Chatops usage

Chatops provides a way to run various automation tasks on GitLab.com using slack.

## Requesting access

There are many situations where GitLabbers may need access to chatops, such
as configuration of feature flags on staging or running `EXPLAIN` queries
against the GitLab.com production replica.  To request access to chatops,
the following steps should be followed:

1. Log into https://ops.gitlab.net/users/sign_in
2. Make sure your username on that gitlab instance is the same as GitLab.com
3. Ask [anyone in the `chatops` project](https://gitlab.com/gitlab-com/chatops/project_members) to add you by running `/chatops run member add <username> gitlab-com/chatops --ops`
