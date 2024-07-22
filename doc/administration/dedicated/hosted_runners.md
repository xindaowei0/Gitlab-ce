---
stage: SaaS Platforms
group: GitLab Dedicated
description: Use hosted runners to run your CI/CD jobs on GitLab Dedicated.
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Hosted runners for GitLab Dedicated

DETAILS:
**Tier:** Ultimate
**Offering:** GitLab Dedicated
**Status:** Beta

> - [Introduced](https://about.gitlab.com/blog/2024/01/31/hosted-runners-for-gitlab-dedicated-available-in-beta/) as [beta](../../policy/experiment-beta-support.md#beta) on GitLab Dedicated in GitLab on January 31, 2024.

NOTE:
To use this feature, you must [purchase a subscription](../../subscriptions/subscription-add-ons.md) for Hosted Runners for GitLab Dedicated. Hosted Runners for Dedicated are available upon invitation for existing GitLab Dedicated customers. To participate in the closed beta of Hosted Runners for Dedicated, reach out to your Customer Success Manager or Account representative.

You can run your CI/CD jobs on GitLab-hosted [runners](../../ci/runners/index.md). These runners are managed by GitLab and fully integrated with your GitLab Dedicated instance.
GitLab-hosted runners for Dedicated are autoscaling [instance runners](../../ci/runners/runners_scope.md#instance-runners),
running on AWS EC2 in the same region as the GitLab Dedicated instance.

[Generall availability](https://gitlab.com/groups/gitlab-com/gl-infra/gitlab-dedicated/-/epics/416) is targeted for Q3 FY25.

## How hosted runners work

When you use hosted runners:

- Each of your jobs runs in a newly provisioned VM, which is dedicated to the specific job.
- The virtual machine where your job runs has sudo access with no password.
- The storage is shared by the operating system, the image with pre-installed software, and a copy of your cloned repository. This means that the available free disk space for your jobs to use is reduced.
- Per default, untagged jobs run on the small Linux x86-64 runner. This can be changed following [Configure hosted runners in GitLab](#configure-hosted-runners-in-gitlab).

### Security of hosted runners

The following section provides an overview of the additional built-in layers that harden the security of the GitLab Runner build environment.

Hosted runners for GitLab Dedicated are configured as such:

- Firewall rules only allow outbound communication from the ephemeral VM to the public internet.
- Inbound communication from the public internet to the ephemeral VM is not allowed.
- Firewall rules do not permit communication between VMs.
- The only internal communication allowed to the ephemeral VMs is from the runner manager.
- VM isolation between job executions.
- Ephemeral runner VMs will only serve a single job and will be deleted right after the job execution.
- On-demand: [Hosted runners can be connected to customers’ AWS accounts via a private link](#configure-outbound-private-link) bypassing the public Internet.

For more information on security, check [hosted runners for GitLab Dedicated Architecture](https://handbook.gitlab.com/handbook/engineering/infrastructure/team/gitlab-dedicated/architecture/#hosted-runners-for-gitlab-dedicated).

### Caching on hosted runners

The hosted runners share a distributed cache stored in a AWS (S3) bucket. Cache contents not updated in the last 14 days are automatically removed, based on the object lifecycle management policy. The maximum size of an uploaded cache artifact can be 5 GB after the cache becomes a compressed archive.

### Pricing of hosted runners

During Beta, hosted runners for GitLab Dedicated are free of charge. The detailed pricing model will be announced with the general availability.

## Hosted runners on Linux

Hosted runners on Linux for GitLab Dedicated use the [Docker Autoscaler](https://docs.gitlab.com/runner/executors/docker_autoscaler.html) executor. Each job gets a Docker environment in a fully isolated, ephemeral virtual machine (VM), and runs on the latest version of Docker Engine.

### Machine types for Linux (x86-64)

GitLab offers the following machine types for hosted runners on Linux x86-64.

| Size     | Runner Tag                    | vCPUs | Memory | Storage |
|----------|-------------------------------|-------|--------|---------|
| Small    | `linux-small-amd64` (default) | 2     | 8 GB   | 30 GB   |
| Medium   | `linux-medium-amd64`          | 4     | 16 GB  | 50 GB   |
| Large    | `linux-large-amd64`           | 8     | 32 GB  | 100 GB  |
| X-Large  | `linux-xlarge-amd64`          | 16    | 64 GB  | 200 GB  |
| 2X-Large | `linux-2xlarge-amd64`         | 32    | 128 GB | 200 GB  |

The machine type and underlying processor type might change. Jobs optimized for a specific processor design might behave inconsistently.

### Container images

As runners on Linux are using the [Docker Autoscaler](https://docs.gitlab.com/runner/executors/docker_autoscaler.html) executor, you can choose any container image by defining the image in your `.gitlab-ci.yml` file. Please be mindful that the selected Docker image is compatible with the underlying processor architecture. See [example `.gitlab-ci.yml` file](../../ci/runners/hosted_runners/linux.md#example-gitlab-ciyml-file).

If no image is set, the default is `ruby:3.1`.

### Docker in Docker support

The runners are configured to run in `privileged` mode to support [Docker in Docker](../../ci/docker/using_docker_build.md#use-docker-in-docker) to build Docker images natively or run multiple containers within your isolated job.

## Create and view hosted runners in Switchboard

### Create hosted runners in Switchboard

You can create hosted runners for your GitLab Dedicated instance using Switchboard.

Prerequisites:

- You must [purchase a subscription](../../subscriptions/subscription-add-ons.md) for Hosted Runners for GitLab Dedicated.

To create a hosted runner:

1. Sign in to [Switchboard](https://console.gitlab-dedicated.com/).
1. At the top of the page, select **Hosted runners**.
1. Select **New hosted runner**.
1. Choose a size for the runner, then select **Create hosted runner**.

You will receive an email notification when your hosted runner is ready to use.

### View hosted runners in Switchboard

You can view all hosted runners for a GitLab Dedicated instance in Switchboard.

To view hosted runners in Switchboard:

1. Sign in to [Switchboard](https://console.gitlab-dedicated.com/).
1. At the top of the page, select **Hosted runners**.
1. Optional. From the list of hosted runners, copy the **Runner ID** of the runner you want to access in GitLab.

## View and configure hosted runners in GitLab

### View hosted runners in GitLab

GitLab administrators can also view the hosted runners for their GitLab Dedicated instance from the **Runners** page in the [Admin area](../../administration/admin_area.md#administering-runners) in GitLab or use the [Runner fleet dashboard](../../ci/runners/runner_fleet_dashboard.md).

### Configure hosted runners in GitLab

GitLab administrators can configure hosted runners for their GitLab Dedicated instance from the **Runners** page in the [Admin area](../../administration/admin_area.md#administering-runners) in GitLab.

Some common tasks include:

- Add [tags to control jobs that a runner can run](../../ci/runners/configure_runners.md#for-an-instance-runner).
- [Change the maximum job timeout](../../ci/runners/configure_runners.md#for-an-instance-runner).

### Disable hosted runners for groups or projects in GitLab

By default, hosted runners are available for all projects and groups in your GitLab Dedicated instance.
GitLab maintainers can disable hosted runners for a [project](../../ci/runners/runners_scope.md#disable-instance-runners-for-a-project) or a [group](../../ci/runners/runners_scope.md#disable-instance-runners-for-a-group).

## How to migrate jobs to hosted runners

To migrate your jobs to use hosted runners, you can:

1. Use the default small Linux x86-64 runner for untagged jobs.
1. Add the appropriate tags to your job configurations in `.gitlab-ci.yml` files:

   ```yaml
   job_name:
     tags:
       - linux-medium-amd64  # Use the medium-sized Linux runner
   ```

1. [Modify the hosted runner tags](#configure-hosted-runners-in-gitlab) in the GitLab Admin area to match your existing job configurations.

NOTE:
GitLab administrators can [configure instance runners in GitLab](#configure-hosted-runners-in-gitlab) to not run untagged jobs.

## Configure Outbound Private Link

Outbound private links allow your GitLab Dedicated instance and the hosted runners for GitLab Dedicated to securely communicate with services running in your VPC on AWS without exposing any traffic to the public internet.

This type of connection allows GitLab-hosted runners connection to:

- access private services, such as custom secrets managers
- artifacts or job images stored in your infrastructure
- deployments into your infrastructure

For more information on how to configure Outbound Private Link for hosted runners for GitLab Dedicated, read [Outbound Private Link](../../administration/dedicated/configure_instance.md#outbound-private-link).

## Hosted runners IP ranges

IP ranges for hosted runners for GitLab Dedicated are available upon request. IP ranges are maintained on a best-effort basis and may change at any time due to changes in the infrastructure. For more information, reach out to your Customer Success Manager or Account representative.
