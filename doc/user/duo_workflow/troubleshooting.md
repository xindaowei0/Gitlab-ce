---
stage: AI-powered
group: Duo Workflow
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Troubleshoot GitLab Duo Workflow
---

{{< details >}}

- Tier: Ultimate
- Offering: GitLab.com
- Status: Experiment

{{< /details >}}

{{< alert type="warning" >}}

This feature is considered [experimental](../../policy/development_stages_support.md) and is not intended for customer usage outside of initial design partners. We expect major changes to this feature.

{{< /alert >}}

## General guidance

If you encounter issues:

1. Ensure that you have the latest version of the GitLab Workflow extension.
1. Ensure that the project you want to use it with meets the [prerequisites](_index.md#prerequisites).
1. Ensure that the folder you opened in VS Code has a Git repository for your GitLab project.
1. Ensure that you've checked out the branch for the code you'd like to change.
1. Check local debugging logs:
   1. For more output in the logs, open the settings:
      1. On macOS: <kbd>Cmd</kbd> + <kbd>,</kbd>
      1. On Windows and Linux: <kbd>Ctrl</kbd> + <kbd>,</kbd>
      1. Search for the setting **GitLab: Debug** and enable it.
   1. Check the language server logs:
      1. To open the logs in VS Code, select **View** > **Output**. In the output panel at the bottom, in the top-right corner, select **GitLab Workflow** or **GitLab Language Server** from the list.
      1. Review for errors, warnings, connection issues, or authentication problems.

## Docker guidance

If you encounter issues with your Docker setup for Duo Workflow, try the following steps.

1. [Install Docker and set the socket file path](docker_set_up.md#install-docker-and-set-the-socket-file-path).
1. Restart your container manager. For example, if you use Colima, `colima restart`.
1. Pull the base Docker image:

   ```shell
   docker pull registry.gitlab.com/gitlab-org/duo-workflow/default-docker-image/workflow-generic-image:v0.0.4
   ```

1. For permission issues, ensure your operating system user has the necessary Docker permissions.
1. Verify Docker's internet connectivity by executing the command `docker image pull redhat/ubi8`.
   If this does not work, the DNS configuration of Colima might be at fault.
   Edit the DNS setting in `~/.colima/default/colima.yaml` to `dns: [1.1.1.1]` and then restart Colima with `colima restart`.
1. Check the executor logs:
   1. Use `docker ps -a | grep duo-workflow` to get the list of Workflow containers and their ids.
   1. Use `docker logs <container_id>` to view the logs for the specific container.

## IDE configuration

Here are know problems that could cause the "Use with a GitLab project" screen.

### No Git Repository

**Issue:** Your workspace doesn't have a Git repository initialized.

**Solution:**

1. Open the **Source Control** view (click the branch icon in the sidebar or press `Ctrl+Shift+G`)
1. Click **Initialize Repository** to create a new repository
1. Once initialized, follow the remote linking steps below

### Git Repository with No GitLab Remote

**Issue:** Your workspace has a Git repository but it's not linked to GitLab.

**Solution:**

1. Open the **Source Control** view
1. Select **Publish Branch** or click **More Actions (...)** > **Remote** > **Add Remote**
1. Enter your GitLab project URL when prompted
1. Select the newly added remote as your upstream

### Multiple GitLab Remotes

**Issue:** Your repository has multiple GitLab remotes configured.

**Solution:**

1. Open the **Source Control** view
1. Click on the current remote name in the status bar
1. Select the appropriate GitLab remote from the dropdown list
1. Ensure the selected remote belongs to a group namespace

### Multiple GitLab Projects in Workspace

**Issue:** Your VS Code workspace contains multiple GitLab projects.

**Solution:**

1. For best results, open a new VS Code window with just one GitLab project
1. Or, in the GitLab extension sidebar, explicitly select the project you want to use
1. Verify you can view issues and merge requests for the selected project

### Project Not in a Group Namespace

**Issue:** GitLab Duo Workflow requires projects that belong to a group namespace.

**Solution:**

1. Open the GitLab extension in your sidebar
1. Verify your project belongs to a group namespace (not a personal namespace)
1. If using a personal project, transfer it to a group in GitLab settings

## Still Having Issues?

Contact your GitLab administrator for assistance.
