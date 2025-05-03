---
stage: Tenant Scale
group: Geo
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Geo Rake tasks
---

{{< details >}}

- Tier: Premium, Ultimate
- Offering: GitLab Self-Managed

{{< /details >}}

GitLab Geo provides several Rake tasks to help you manage and troubleshoot your Geo deployment.

You can perform GitLab Rake tasks by using:

- `gitlab-rake <raketask>` for [Linux package](https://docs.gitlab.com/omnibus/) and [GitLab Helm chart](https://docs.gitlab.com/charts/troubleshooting/kubernetes_cheat_sheet.html#gitlab-specific-kubernetes-information) installations.
- `bundle exec rake <raketask>` for [self-compiled](../../install/installation.md) installations.

## Geo health check tasks

### `geo:check`

Checks the health and status of a Geo deployment.

```shell
sudo gitlab-rake geo:check
```

### `geo:site:role`

Prints the Geo site role - 'primary', 'secondary', or 'misconfigured'.

```shell
sudo gitlab-rake geo:site:role
```

### `geo:status`

Prints information about the status of a secondary Geo site.

```shell
sudo gitlab-rake geo:status
```

This command is only available on a secondary site.

### `geo:check_replication_verification_status`

Checks the replication and verification status of a secondary Geo site.

```shell
sudo gitlab-rake geo:check_replication_verification_status
```

This command is only available on a secondary site and exits with a non-zero status code if replication is not up-to-date.

## Geo troubleshooting tasks

### `geo:failures:dump`

Dumps information about Geo replication failures on a secondary site. This task helps troubleshoot synchronization and verification issues by displaying the most common failure types and counts.

```shell
sudo gitlab-rake geo:failures:dump
```

The task provides a summary of:

- Sync failures
- Verification failures
- Primary checksum failures

#### Configuration options

You can configure the task with the following environment variables:

- `LIMIT`: Number of failures to display for each type (default: 10)

  ```shell
  LIMIT=20 sudo gitlab-rake geo:failures:dump
  ```

- `SAMPLES`: Whether to show sample registry rows for each failure type (default: false)

  ```shell
  SAMPLES=true sudo gitlab-rake geo:failures:dump
  ```

When `SAMPLES=true` is set, the task displays sample registry rows for each failure type, which can help identify patterns or specific issues with replication.

This command should be run on a secondary site. If run on a primary site, it will return an error message.

## Geo maintenance tasks

### `geo:set_primary_node`

Makes the current node the Geo primary.

```shell
sudo gitlab-rake geo:set_primary_node
```

### `geo:set_secondary_as_primary`

Makes the current secondary node the primary.

```shell
sudo gitlab-rake geo:set_secondary_as_primary
```

Optionally, you can enable silent mode:

```shell
ENABLE_SILENT_MODE=true sudo gitlab-rake geo:set_secondary_as_primary
```

### `geo:update_primary_node_url`

Updates the Geo primary node URL.

```shell
sudo gitlab-rake geo:update_primary_node_url
```

### `geo:prevent_updates_to_primary_site`

Prevents updates to the primary site when preparing for failover.

```shell
sudo gitlab-rake geo:prevent_updates_to_primary_site
```

This command is only available on a primary site.

### `geo:wait_until_replicated_and_verified`

Waits until all data is replicated and verified on a secondary site.

```shell
sudo gitlab-rake geo:wait_until_replicated_and_verified
```

This command is only available on a secondary site.

## Related documentation

- [Using a Geo server](../geo/replication/usage.md)
- [Troubleshooting Geo](../geo/replication/troubleshooting/common.md)
- [Geo synchronization verification and troubleshooting](../geo/replication/troubleshooting/synchronization_verification.md)
