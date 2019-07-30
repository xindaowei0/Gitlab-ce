# Creating a username and password for Jira Server

To allow GitLab access to Jira projects, you need to:

- Create a Jira user to be used by GitLab: `gitlab`.
- Create a Jira group, to which you will grant access to Jira projects: `gitlab-developers`.
- Assign the new user to the new group.
- Grant permissions to the new group.

1. Log in to your Jira instance as an administrator.

1. Go to **Jira Administration > User Management**.

1. Click **Users** in the sidebar.

1. Click **Create**.
    - Complete the following fields:
      - Email address
      - Full name
      - Username
      - Password
    - Select the **Jira Software** checkbox.
    - Click **Create user**.

1. Go to **Jira Administration > User Management**.

1. Click **Groups** in the sidebar.

1. Enter `gitlab-developers` in the **Name** field, and click **Add group**.

1. Click **Edit members** in the **gitlab-developers** row.

1. Enter the username of the newly-created user in **Add members to selected group(s)**.

1. Click **Add selected users**.

   The `gitlab-developers` group should now appear in **Group member(s)**.

1. Click the cog icon, and select **Issues**.

1. Click **Permission Schemes**.

1. Click **Add Permission Scheme**.

1. In the **Add Permission Scheme** form, enter a **Name**, and a brief **Description**.

1. Click **Add**.

   You'll then be at the **Permission Schemes** page.

1. Locate the new permissions scheme, and click **Permissions** in the **Actions** column.

1. Click **Edit** beside the **Administer Projects** permission.

   You'll then see the **Grant permission** dialog.

1. Click **Group**.

1. Select **gitlab-developers** from the **Group** dropdown.

1. Click **Grant**.

The Jira configuration is complete. You need the new Jira username and password to complete the integration of GitLab and Jira.

Continue to [configuring GitLab](jira.md#configuring-gitlab).
