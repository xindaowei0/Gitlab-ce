---
stage: AI-powered
group: AI Framework
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Set up GitLab Duo with Amazon Q
---

{{< details >}}

- Tier: Ultimate
- Add-on: GitLab Duo with Amazon Q
- Offering: GitLab Self-Managed
- Status: Preview/Beta

{{< /details >}}

{{< history >}}

- Introduced as an [experiment](../../policy/development_stages_support.md#experiment) in GitLab 17.7 [with a flag](../../administration/feature_flags.md) named `amazon_q_integration`. Disabled by default.
- Feature flag `amazon_q_integration` removed in GitLab 17.8.

{{< /history >}}

To use GitLab Duo with Amazon Q, [request access to a lab environment](https://about.gitlab.com/partners/technology-partners/aws/#interest).

If you'd prefer to set up GitLab Duo with Amazon Q on GitLab Self-Managed,
complete the following steps, which create a trust policy and managed policy that are managed by Amazon.

If you'd prefer, you can choose to [set up GitLab Duo with Amazon Q manually](manual_setup.md).

## Set up GitLab Duo with Amazon Q

To set up GitLab Duo with Amazon Q:

- [Complete the prerequisites](#prerequisites)
- [Get values from GitLab](#get-values-from-gitlab)
- [Create resources in Amazon Q Developer](#create-resources-in-amazon-q-developer)
- [Enter the ARN in GitLab and enable Amazon Q](#enter-the-arn-in-gitlab-and-enable-amazon-q)

### Prerequisites

You must have GitLab Self-Managed:

- On GitLab 17.8 or later.
- On an instance in AWS. The instance must allow incoming network access to Amazon Q services originating from these IP addresses:
  - `34.228.181.128`
  - `44.219.176.187`
  - `54.226.244.221`
- With an HTTPS URL that can be accessed by Amazon Q (the SSL certificate must not be self-signed).
  For more details about SSL, see [Configure SSL for a Linux package installation](https://docs.gitlab.com/omnibus/settings/ssl/).
- With an Ultimate subscription that is synchronized with GitLab, and
  the GitLab Duo with Amazon Q add-on.

### Get values from GitLab

Before you create resources in Amazon Q Developer, you need some values from GitLab.

Prerequisites:

- You must be a GitLab administrator.

Open a tab with the values you need:

1. Sign in to GitLab.
1. On the left sidebar, at the bottom, select **Admin**.
1. Select **Settings > General**.
1. Expand **GitLab Duo with Amazon Q**.
1. Select **View configuration setup**.
1. Under **Setup**, show the identity provider values.
1. Leave this tab open so you can copy these values into the Amazon Q Developer console.

### Create resources in Amazon Q Developer

Now create a profile and resources in the Amazon Q Developer console.

1. Open the [Amazon Q Developer console](https://us-east-1.console.aws.amazon.com/amazonq/developer/home#/gitlab).
1. Select **Amazon Q Developer in GitLab**.
1. Select **Get Started**.
1. For **Profile name**, enter a unique profile name for your region. For example, `QDevProfile-us-east-1`.
1. Optional. For **Profile description - optional**, enter a description.
1. Select **Create**.
1. For step 1, choose an existing or new OpenID Connect provider.
   - To use an existing provider, use the **Instance ID** from GitLab.
   - To create a new provider, use the **Provider URL** and **Audience** values from GitLab.

1. For step 2:
   1. For **GitLab instance ID**, use the **Instance ID** value from GitLab.
   1. For **Role name**, enter a name. For example, `Amazon Q Developer in GitLab`.
1. Select **Configure**. An IAM role, a role trust policy, and a managed policy is created.
1. Copy the **IAM role ARN** value.

### Enter the ARN in GitLab and enable Amazon Q

Now, enter the ARN into GitLab and determine which groups and projects can access the feature.

Prerequisites:

- You must be a GitLab administrator.

To finish setup:

1. Return to GitLab.
1. Under **IAM role's ARN**, paste the ARN.
1. To determine which groups and projects can use GitLab Duo with Amazon Q, choose an option:
   - To turn it on for the instance, but let groups and projects turn it off, select **On by default**.
     - Optional. Choose to have Amazon Q automatically review code in merge requests.
   - To turn it off for the instance, but let groups and projects turn it on, select **Off by default**.
   - To turn it off for the instance, and to prevent groups or projects from ever turning it on, select **Always off**.

1. Select **Save changes**.

When you save, an API should contact the AI Gateway to create an OAuth application on Amazon Q.

To confirm that it was successful:

- In the Amazon CloudWatch console log, check for a `204` status code. For more information, see
  [What is Amazon CloudWatch](https://docs.aws.amazon.com/AmazonCloudWatch/latest/monitoring/WhatIsCloudWatch.html)?
- In GitLab, a notification that says `Amazon Q settings have been saved` is displayed.
- In GitLab, on the left sidebar, select **Applications**. The Amazon Q OAuth application is displayed.

## Turn off GitLab Duo with Amazon Q

You can turn off GitLab Duo with Amazon Q for the instance, group, or project.

### Turn off for the instance

Prerequisites:

- You must be an administrator.

To turn off GitLab Duo with Amazon Q for the instance:

1. On the left sidebar, at the bottom, select **Admin**.
1. Select **Settings > General**.
1. Expand **GitLab Duo with Amazon Q**.
1. Select **View configuration setup**.
1. Select **Always off**.
1. Select **Save changes**.

### Turn off for a group

Prerequisites:

- You must have the Owner role for a group.

To turn off GitLab Duo with Amazon Q for a group:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Settings > General**.
1. Expand **Amazon Q**.
1. Choose an option:
   - To turn it off for the group, but let other groups or projects turn it on, select **Off by default**.
   - To turn if off for the group, and to prevent other groups or projects from turning it on, select **Always off**.
1. Select **Save changes**.

### Turn off for a project

Prerequisites:

- You must have the Owner role for a project.

To turn off GitLab Duo with Amazon Q for a project:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Settings > General**.
1. Under **Amazon Q**, turn the toggle off.
1. Select **Save changes**.

## Troubleshooting

If you experience issues connecting GitLab to Amazon Q,
ensure your GitLab installation meets [all the prerequisites](#prerequisites).
