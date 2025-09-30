---
stage: Package
group: Package Registry
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Virtual registries cleanup policies API
---

{{< details >}}

- Tier: Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

{{< alert type="flag" >}}

The availability of these endpoints is controlled by a feature flag.
For more information, see the history.
These endpoints are available in [experimental](../policy/development_stages_support.md#experiment).
Review the documentation carefully before you use them.

{{< /alert >}}

Use this API to:

- Create and manage virtual registries cleanup policies.
- Configure cleanup schedules and retention settings.
- Automatically clean up unused cache entries.

## Manage cleanup policies

Use the following endpoints to create and manage virtual registries cleanup policies.

### List cleanup policies

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/TBD) in GitLab 18.5 [with a flag](../administration/feature_flags/_index.md) named `virtual_registry_cleanup_policies`. Disabled by default.

{{< /history >}}

Returns the cleanup policy for a group. Since each group can have only one cleanup policy, this endpoint returns either an empty array or an array with a single policy.

```plaintext
GET /groups/:id/-/virtual_registries/cleanup/policies
```

Supported attributes:

| Attribute | Type | Required | Description |
|:----------|:-----|:---------|:------------|
| `id` | string/integer | yes | The group ID or full group path. Must be a top-level group. |

Example request:

```shell
curl --header "PRIVATE-TOKEN: <your_access_token>" \
     --header "Accept: application/json" \
     --url "https://gitlab.example.com/api/v4/groups/5/-/virtual_registries/cleanup/policies"
```

Example response:

```json
[
  {
    "id": 1,
    "group_id": 5,
    "next_run_at": "2024-06-06T12:28:27.855Z",
    "last_run_at": "2024-05-30T12:28:27.855Z",
    "last_run_deleted_size": 1048576,
    "last_run_deleted_entries_count": 25,
    "keep_n_days_after_download": 30,
    "status": "scheduled",
    "cadence": 7,
    "enabled": true,
    "failure_message": null,
    "last_run_detailed_metrics": {
      "maven": {
        "deleted_entries_count": 25,
        "deleted_size": 1048576
      }
    },
    "created_at": "2024-05-30T12:28:27.855Z",
    "updated_at": "2024-05-30T12:28:27.855Z"
  }
]
```

### Create a cleanup policy

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/TBD) in GitLab 18.5 [with a flag](../administration/feature_flags/_index.md) named `virtual_registry_cleanup_policies`. Disabled by default.

{{< /history >}}

Creates a cleanup policy for a group. Each group can have only one cleanup policy.

```plaintext
POST /groups/:id/-/virtual_registries/cleanup/policies
```

| Attribute | Type | Required | Description |
| --------- | ---- | -------- | ----------- |
| `id` | string/integer | yes | The group ID or full group path. Must be a top-level group. |
| `enabled` | boolean | no | Boolean to enable/disable the policy. |
| `keep_n_days_after_download` | integer | no | Number of days after which unused cache entries should be cleaned up. Must be between 1 and 365. |
| `cadence` | integer | no | How often the cleanup policy should run (daily, weekly, monthly, etc.). Must be in [1, 7, 14, 30, 90]. |

Example request:

```shell
curl --request POST \
     --header "PRIVATE-TOKEN: <your_access_token>" \
     --header "Content-Type: application/json" \
     --header "Accept: application/json" \
     --data '{"enabled": true, "keep_n_days_after_download": 30, "cadence": 7}' \
     --url "https://gitlab.example.com/api/v4/groups/5/-/virtual_registries/cleanup/policies"
```

Example response:

```json
{
  "id": 1,
  "group_id": 5,
  "next_run_at": "2024-06-06T12:28:27.855Z",
  "last_run_at": null,
  "last_run_deleted_size": null,
  "last_run_deleted_entries_count": null,
  "keep_n_days_after_download": 30,
  "status": "pending",
  "cadence": 7,
  "enabled": true,
  "failure_message": null,
  "last_run_detailed_metrics": null,
  "created_at": "2024-05-30T12:28:27.855Z",
  "updated_at": "2024-05-30T12:28:27.855Z"
}
```

### Get a cleanup policy

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/TBD) in GitLab 18.5 [with a flag](../administration/feature_flags/_index.md) named `virtual_registry_cleanup_policies`. Disabled by default.

{{< /history >}}

Gets a specific cleanup policy.

```plaintext
GET /virtual_registries/cleanup/policies/:id
```

Parameters:

| Attribute | Type | Required | Description |
| --------- | ---- | -------- | ----------- |
| `id` | integer | yes | The ID of the cleanup policy. |

Example request:

```shell
curl --header "PRIVATE-TOKEN: <your_access_token>" \
     --header "Accept: application/json" \
     --url "https://gitlab.example.com/api/v4/virtual_registries/cleanup/policies/1"
```

Example response:

```json
{
  "id": 1,
  "group_id": 5,
  "next_run_at": "2024-06-06T12:28:27.855Z",
  "last_run_at": "2024-05-30T12:28:27.855Z",
  "last_run_deleted_size": 1048576,
  "last_run_deleted_entries_count": 25,
  "keep_n_days_after_download": 30,
  "status": "scheduled",
  "cadence": 7,
  "enabled": true,
  "failure_message": null,
  "last_run_detailed_metrics": {
    "maven": {
      "deleted_entries_count": 25,
      "deleted_size": 1048576
    }
  },
  "created_at": "2024-05-30T12:28:27.855Z",
  "updated_at": "2024-05-30T12:28:27.855Z"
}
```

### Update a cleanup policy

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/TBD) in GitLab 18.5 [with a flag](../administration/feature_flags/_index.md) named `virtual_registry_cleanup_policies`. Disabled by default.

{{< /history >}}

Updates a specific cleanup policy.

```plaintext
PATCH /virtual_registries/cleanup/policies/:id
```

| Attribute | Type | Required | Description |
| --------- | ---- | -------- | ----------- |
| `id` | integer | yes | The ID of the cleanup policy. |
| `enabled` | boolean | no | Boolean to enable/disable the policy. |
| `keep_n_days_after_download` | integer | no | Number of days after which unused cache entries should be cleaned up. Must be between 1 and 365. |
| `cadence` | integer | no | How often the cleanup policy should run (daily, weekly, monthly, etc.). Must be in [1, 7, 14, 30, 90]. |

{{< alert type="note" >}}

You must provide at least one of the optional parameters in your request.

{{< /alert >}}

Example request:

```shell
curl --request PATCH \
     --header "PRIVATE-TOKEN: <your_access_token>" \
     --header "Content-Type: application/json" \
     --data '{"keep_n_days_after_download": 60}' \
     --url "https://gitlab.example.com/api/v4/virtual_registries/cleanup/policies/1"
```

Example response:

```json
{
  "id": 1,
  "group_id": 5,
  "next_run_at": "2024-06-06T12:28:27.855Z",
  "last_run_at": "2024-05-30T12:28:27.855Z",
  "last_run_deleted_size": 1048576,
  "last_run_deleted_entries_count": 25,
  "keep_n_days_after_download": 60,
  "status": "scheduled",
  "cadence": 7,
  "enabled": true,
  "failure_message": null,
  "last_run_detailed_metrics": {
    "maven": {
      "deleted_entries_count": 25,
      "deleted_size": 1048576
    }
  },
  "created_at": "2024-05-30T12:28:27.855Z",
  "updated_at": "2024-05-30T12:28:27.855Z"
}
```

### Delete a cleanup policy

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/TBD) in GitLab 18.5 [with a flag](../administration/feature_flags/_index.md) named `virtual_registry_cleanup_policies`. Disabled by default.

{{< /history >}}

Deletes a specific cleanup policy.

```plaintext
DELETE /virtual_registries/cleanup/policies/:id
```

| Attribute | Type | Required | Description |
| --------- | ---- | -------- | ----------- |
| `id` | integer | yes | The ID of the cleanup policy. |

Example request:

```shell
curl --request DELETE --header "PRIVATE-TOKEN: <your_access_token>" \
     --header "Accept: application/json" \
     --url "https://gitlab.example.com/api/v4/virtual_registries/cleanup/policies/1"
```

If successful, returns a [`204 No Content`](rest/troubleshooting.md#status-codes) status code.
