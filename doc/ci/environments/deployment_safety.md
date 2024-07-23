---
stage: Deploy
group: Environments
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Deployment safety

DETAILS:
**Tier:** Free, Premium, Ultimate
**Offering:** GitLab.com, Self-managed, GitLab Dedicated

Deployment jobs are a specific type of CI/CD job that can be more sensitive than other pipeline jobs. GitLab offers several features to help maintain deployment security and stability.

## Deployment safety features

GitLab provides the following features to enhance deployment safety:

- Restricted write access to critical environments
- Prevention of concurrent deployments
- Deployment freezes
- Protection of production secrets
- Separate projects for deployments
- Protection of CI/CD configuration files
- Deployment approvals

<i class="fa fa-youtube-play youtube" aria-hidden="true"></i>
For an overview, see [How to secure your CD pipelines/workflow](https://www.youtube.com/watch?v=Mq3C1KveDc0).
<!-- Video published on 2021-03-16 -->

## Restrict write access to a critical environment

To restrict write access to a critical environment:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > CI/CD**.
1. Expand **Protected environments**.
1. Select **Protect an environment**.
1. From the **Environment** dropdown list, select the environment you want to protect.
1. Set the deployment access levels and the required approval rules.
1. Select **Protect**.

For more information, see [Protected environments](protected_environments.md).

## Ensure only one deployment job runs at a time

To ensure only one deployment job runs at a time:

1. Edit your `.gitlab-ci.yml` file.
1. Add the `resource_group` keyword to your deployment job.
1. Set a unique name for the resource group.

For example:

```yaml
deploy:
 script: deploy-to-prod
 resource_group: prod
```

### Pipeline example

This configuration prevents concurrent deployments. Here's how the pipeline flow improves:

Before using resource groups:

1. The `deploy` job in Pipeline-A starts running.
1. The `deploy` job in Pipeline-B starts running concurrently.
1. The `deploy` job in Pipeline-A finishes.
1. The `deploy` job in Pipeline-B finishes.

After using resource groups:

1. The `deploy` job in Pipeline-A starts running.
1. The `deploy` job in Pipeline-B waits for Pipeline-A to finish.
1. The `deploy` job in Pipeline-A finishes.
1. The `deploy` job in Pipeline-B starts running.

## Prevent outdated deployment jobs

To prevent older deployment jobs from running when a newer deployment job starts:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > CI/CD**.
1. Expand **General pipelines**.
1. Select the **Prevent outdated deployment jobs** checkbox.
1. Select **Save changes**.

### Configure job retries for rollback deployments

To configure job retries for rollback deployments:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > CI/CD**.
1. Expand **General pipelines**.
1. Select or clear the **Allow job retries for rollback deployments** checkbox.
1. Select **Save changes**.

### Pipeline example

This feature improves pipeline flow as follows.

Before enabling the feature:

1. Pipeline-A is created on the default branch.
1. Later, Pipeline-B is created on the default branch (with a newer commit SHA).
1. The `deploy` job in Pipeline-B finishes first and deploys the newer code.
1. The `deploy` job in Pipeline-A finishes later and deploys the older code, overwriting the newer deployment.

After enabling the feature:

1. Pipeline-A is created on the default branch.
1. Later, Pipeline-B is created on the default branch (with a newer SHA).
1. The `deploy` job in Pipeline-B finishes first and deploys the newer code.
1. The `deploy` job in Pipeline-A fails, preventing it from overwriting the deployment from the newer pipeline.

## Set up a deploy freeze

To set up a deploy freeze:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Deployments > Freeze periods**.
1. Select **New freeze period**.
1. Enter the details for the freeze period.
1. Select **Create freeze period**.

For more information, see [Prevent unintentional releases by setting a deploy freeze](../../user/project/releases/index.md#prevent-unintentional-releases-by-setting-a-deploy-freeze).

## Protect production secrets

To protect production secrets:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > CI/CD**.
1. Expand **Variables**.
1. Select **Add variable**.
1. Enter the details for your variable.
1. Select the **Protect variable** checkbox.
1. Optional. Select the **Mask variable** checkbox.
1. Select **Add variable**.

For more information, see [Protect a CI/CD variable](../variables/index.md#protect-a-cicd-variable).

## Use a separate project for deployments

To use a separate project for deployments:

1. Create a new project for your deployment configuration.
1. Set up the necessary permissions for this new project.
1. Configure [multi-project pipelines](../pipelines/downstream_pipelines.md#multi-project-pipelines) to connect your development projects to the deployment project.

## Protect `.gitlab-ci.yml` from change

To protect your `.gitlab-ci.yml` file from unauthorized changes:

1. Create a separate repository for your CI/CD configuration.
1. In your main project, on the left sidebar, select **Search or go to** and find your project.
1. Select **Settings > CI/CD**.
1. Expand **General pipelines**.
1. In the **Custom CI configuration path** text box, enter the path to your CI/CD configuration file in the separate repository.
1. Select **Save changes**.

For more information, see [Specify a custom CI/CD configuration file](../pipelines/settings.md#specify-a-custom-cicd-configuration-file).

## Related topics

- [Deployment jobs](../jobs/index.md#deployment-jobs)
- [Project members permissions](../../user/permissions.md#project-members-permissions)
- [Protected branches](../../user/project/protected_branches.md)
- [Protected tags](../../user/project/protected_tags.md)
- [Pipeline security](../pipelines/index.md#pipeline-security-on-protected-branches)
- [Deployment approvals](deployment_approvals.md)
