---
stage: Security Risk Management
group: Security Policies
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Scheduled pipeline execution policies (Experimental)
---

{{< details >}}

- Tier: Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

{{< history >}}

- [Introduced](https://gitlab.com/groups/gitlab-org/-/epics/14147) as an experiment in GitLab 18.0 with an experimental flag named `scheduled_pipeline_execution_policy_type` defined in the `policy.yml` file.

{{< /history >}}

Pipeline execution policies allow you to enforce custom CI jobs within your projects' pipelines. With scheduled pipeline execution policies, you can extend this enforcement to run on a regular cadence (daily, weekly, or monthly), ensuring compliance scripts, security scans, or other custom CI are executed even when there are no new commits.

## Overview

Scheduled pipeline execution policies provide a flexible tool for compliance and security by enforcing pipeline creations on a regular schedule. Unlike regular pipeline execution policies that inject or override jobs in existing pipelines, scheduled policies create new pipelines that run independently on the schedule you define.

Common use cases include:

- Enforcing security scans on a regular cadence to meet compliance requirements
- Checking project configurations periodically
- Running dependency scans on inactive repositories to detect newly discovered vulnerabilities
- Executing compliance reporting scripts on a schedule

## Enabling scheduled pipeline execution policies

Scheduled pipeline execution policies are currently available as an experimental feature. To enable this feature in your environment, you need to add it to the `experiments` section of your security policy configuration (`.gitlab/security-policies/policy.yml` YAML file stored in your Security Policy Project):

```yaml
experiments:
  pipeline_execution_schedule_policy:
    enabled: true
```

> **Note:** This feature is experimental and may change in future releases. We recommend testing it thoroughly in a non-production environment and do not recommend use in production as it may be unstable.

## Configuration

To configure a scheduled pipeline execution policy, add a `pipeline_execution_schedule_policy` section to your security policy project's `.gitlab/security-policies/policy.yml` file:

```yaml
pipeline_execution_schedule_policy:
- name: Scheduled Pipeline Execution Policy
  description: ''
  enabled: true
  content:
    include:
    - project: your-group/your-project
      file: security-scan.yml
  schedules:
  - type: daily
    start_time: '10:00'
    time_window:
      value: 600
      distribution: random
```

### Schedule configuration schema

The `schedules` section allows you to configure when security policy jobs run automatically. You can create daily, weekly, or monthly schedules with specific execution times and distribution windows.

### Schedules configuration options

The `schedules` section supports the following options:

| Parameter | Description |
|-----------|-------------|
| `type` | Schedule type: `daily`, `weekly`, or `monthly` |
| `start_time` | Time to start the schedule in 24-hour format (HH:MM) |
| `time_window` | Time window over which to distribute pipeline executions |
| `time_window.value` | Duration in seconds (minimum: 600, maximum: 2629746) |
| `time_window.distribution` | Distribution method (currently only `random` is supported) |
| `timezone` | IANA timezone identifier (defaults to UTC if not specified) |
| `days` | For weekly schedules only: Array of days when the schedule runs (e.g., `["Monday", "Friday"]`) |
| `days_of_month` | For monthly schedules only: Array of dates when the schedule runs (e.g., `[1, 15]`, values from 1-31) |
| `snooze` | Optional configuration to temporarily pause the schedule |
| `snooze.until` | ISO8601 date and time when the schedule will resume (format: `2025-06-13T20:20:00+00:00`) |
| `snooze.reason` | Optional documentation explaining why the schedule is snoozed |

### Schedule types

#### Daily schedule example

```yaml
schedules:
  - type: daily
    start_time: "01:00"
    time_window:
      value: 3600  # 1 hour window
      distribution: random
    timezone: "America/New_York"
```

#### Weekly schedule example

```yaml
schedules:
  - type: weekly
    days:
      - Monday
      - Wednesday
      - Friday
    start_time: "04:30"
    time_window:
      value: 7200  # 2 hour window
      distribution: random
    timezone: "Europe/Berlin"
```

#### Monthly schedule example

```yaml
schedules:
  - type: monthly
    days_of_month:
      - 1
      - 15
    start_time: "02:15"
    time_window:
      value: 14400  # 4 hour window
      distribution: random
    timezone: "Asia/Tokyo"
```

### Time window distribution

To prevent overwhelming your CI/CD infrastructure when applying policies to many projects, scheduled pipeline execution policies distribute pipeline creation across a time window:

- `random`: Pipelines are randomly distributed within the specified time window
- The minimum time window is 10 minutes (600 seconds), and the maximum is approximately 1 month (2,629,746 seconds)
- For monthly schedules, if you specify dates that don't exist in certain months (like 31 for February), those runs will be skipped
- A scheduled policy can only have one schedule configuration at a time

## Snoozing scheduled pipeline execution policies

You can temporarily pause scheduled pipeline execution policies using the snooze feature. This is useful during maintenance windows, holidays, or when you need to prevent scheduled pipelines from running for a specific period.

### How snoozing works

When you snooze a scheduled pipeline execution policy:

- No new scheduled pipelines will be created during the snooze period
- Already created pipelines will continue to execute
- The policy remains enabled but in a snoozed state
- After the snooze period expires, scheduled pipeline execution resumes automatically

### Configuring snooze

To snooze a scheduled pipeline execution policy, add a `snooze` section to the schedule configuration:

```yaml
pipeline_execution_schedule_policy:
- name: Weekly Security Scan
  description: 'Run security scans every week'
  enabled: true
  content:
    include:
    - project: your-group/your-project
      file: security-scan.yml
  schedules:
  - type: weekly
    start_time: '02:00'
    time_window:
      value: 3600
      distribution: random
    timezone: UTC
    days:
      - Monday
    snooze:
      until: "2025-06-26T16:27:00+00:00"  # ISO8601 format
      reason: "Critical production deployment"
```

The `snooze.until` parameter specifies when the snooze period ends using the ISO8601 format: `YYYY-MM-DDThh:mm:ss+00:00` where:

- `YYYY-MM-DD`: Year, month, and day
- `T`: Separator between date and time
- `hh:mm:ss`: Hours, minutes, and seconds in 24-hour format
- `+00:00`: Timezone offset from UTC (or Z for UTC)

For example, `2025-06-26T16:27:00+00:00` represents June 26, 2025, at 4:27 PM UTC.

### Removing a snooze

To remove a snooze before its expiration time, simply remove the `snooze` section from the policy configuration or set a past date for the `until` value.

## Requirements

To use scheduled pipeline execution policies:

1. Store your CI configuration in your security policy project or in a project accessible by the security policy bot
1. Enable the "Grant security policy project access to CI/CD configuration" setting in your security policy project's **Settings > General > Visibility, project features, permissions** section
1. Ensure your CI configuration includes appropriate workflow rules for scheduled pipelines

The security policy bot is a system account that GitLab automatically creates to handle the execution of security policies. When you enable the appropriate settings, this bot is granted the necessary permissions to access CI/CD configurations and run scheduled pipelines. This is only necessary if the CI/CD configurations is not in a public project.

## Limitations

- Scheduled pipeline execution policies are limited to running on default branches only
- Time windows must be at least 10 minutes (600 seconds) to ensure proper distribution of pipelines
- The maximum number of scheduled pipeline execution policies per security policy project is limited to 1 policy with 1 schedule
- This feature is currently experimental and may change in future releases
- Scheduled pipelines may be delayed if there are insufficient runners available
- The maximum frequency for schedules is daily

## Troubleshooting

If your scheduled pipelines are not running as expected, follow these troubleshooting steps:

1. **Verify experimental flag**: Ensure that the `pipeline_execution_schedule_policy: enabled: true` flag is set in the `experiments` section of your `policy.yml` file.
1. **Check policy access**: Verify that your security policy project has access to the CI/CD configuration:
   - Go to the security policy project's **Settings > General > Visibility, project features, permissions**
   - Ensure the "Pipeline execution policies" setting is enabled
1. **Validate CI configuration**:
   - Check that the CI configuration file exists at the specified path
   - Verify the configuration is valid by running a manual pipeline
   - Ensure the configuration includes appropriate workflow rules for scheduled pipelines
1. **Verify policy configuration**:
   - Ensure the policy is enabled (`enabled: true`)
   - Verify the schedule configuration has the correct format and valid values
   - Check that the timezone setting is correct (if specified)
1. **Review logs and activity**:
   - Check the security policy project's CI/CD pipeline logs for any errors
1. **Check runner availability**:
   - Ensure that runners are available and configured properly
   - Verify that runners have the capacity to handle the scheduled jobs
