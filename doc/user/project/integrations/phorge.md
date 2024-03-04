---
stage: Manage
group: Import and Integrate
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Phorge

DETAILS:
**Tier:** Free, Premium, Ultimate
**Offering:** SaaS, self-managed

> - [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/145863) in GitLab 16.10.

You can use [Phorge](https://we.phorge.it/) as an external issue tracker.
To enable the Phorge integration in a project:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > Integrations**.
1. Select **Phorge**.
1. Under **Enable integration**, select the **Active** checkbox.
1. Fill in the required fields:

   - **Project URL**: The URL to the Phorge project to link to this GitLab project.
   - **Issue URL**: The URL to the Phorge project issue to link to this GitLab project.
     The URL must contain `:id`. GitLab replaces this token with the Phorge Maniphest task ID (e.g. `T123`).
   - **New issue URL**: URL to create a new maniphest task item. You may wish
     to prefill a specific set of tags related to this project using `?tags=`.

1. Optional. Select **Test settings**.
1. Select **Save changes**.

After you have configured and enabled Phorge, you see the Phorge link on the GitLab project pages,
which takes you to your Phorge project.

## Reference Phorge issues/tasks in GitLab

You can reference your Phorge Maniphest tasks using:

- `T<ID>`, where `<ID>` is a Phorge Maniphest task ID number (example `T123`).
