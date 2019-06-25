# Creating an API token in Jira cloud

An API token is needed when integrating with Jira Cloud, follow the steps
below to create one:

1. Log in to <https://id.atlassian.com/manage/api-tokens> with your email address.

NOTE: **Note**
It is important that the user associated with this email address has *write* access to projects in Jira.
1. Click **Create API token**.

![Jira API token](img/jira_api_token_menu.png)

![Jira API token](img/jira_api_token.png)

1. Click **Copy to clipboard**, or click **View** and write down the new API token. It is required when [configuring GitLab](`jira.md#configuring-gitlab`).

NOTE: **Note**
It is important that the user associated with this email has 'write' access to projects in Jira.

The Jira configuration is complete. You are going to need this new created token and the email you used to log in when [configuring GitLab in the next section](jira.md#configuring-gitlab).
