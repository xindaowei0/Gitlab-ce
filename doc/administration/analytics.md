---
stage: Plan
group: Optimize
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# Use ClickHouse for analytics reports

DETAILS:
**Tier:** Premium, Ultimate
**Offering:** SaaS, self-managed

> - ClickHouse data collector [introduced](https://gitlab.com/gitlab-org/gitlab/-/issues/414610) in GitLab 16.3 [with a flag](../administration/feature_flags.md) named `clickhouse_data_collection`. Disabled by default.

[Contribution Analytics](../user/group/contribution_analytics/index.md) report and [Value Stream Dashboard](../user/analytics/value_streams_dashboard.md#dashboard-metrics-and-drill-down-reports) contributors count metric can use ClickHouse as a data source.

To enable ClickHouse where supported:

1. On the left sidebar, at the bottom, select **Admin Area**.
1. Select **Settings > General**.
1. Go to **Analytics** section
1. Mark the checkbox "Enable ClickHouse". The checkbox will be available only if ClickHouse is [configured on your instance](../integration/clickhouse.md).
