# Creating an API token in Jira Cloud

An API token is needed when integrating with Jira Cloud, follow the steps
below to create one:

1. Log in to <https://id.atlassian.com/manage/api-tokens> with your email address.

   NOTE: **Note**
   It is important that the user associated with this email address has *write* access
   to projects in Jira.

1. Click **Create API token**.
![Create Jira API token](img/jira_api_token_menu.png)

1. Click **Copy to clipboard**, or click **View** and write down the new API token.
![View Jira API token](img/jira_api_token.png)

The Jira configuration is complete. You need the newly created API token, and the associated email address to complete the integration of GitLab and Jira.

Continue to [configuring GitLab](jira.md#configuring-gitlab).
