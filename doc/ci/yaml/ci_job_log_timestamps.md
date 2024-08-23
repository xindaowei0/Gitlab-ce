---
stage: Verify
group: Runner
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# CI/CD log timestamps

DETAILS:
**Tier:** Free, Premium, Ultimate
**Offering:** GitLab.com, Self-managed, GitLab Dedicated

> - [Introduced](https://gitlab.com/gitlab-org/gitlab/-/issues/455582) in GitLab 17.1 [with a flag](../../administration/feature_flags.md) named `parse_ci_job_timestamps`. Disabled by default.
> - Feature flag `parse_ci_job_timestamps` [removed](https://gitlab.com/gitlab-org/gitlab/-/issues/464785) in GitLab 17.2.


**Prerequisites:**

- You must be on GitLab Runner 17.0 and later.
- An administrator must enable the `FF_TIMESTAMPS` variable in `.gitlab-ci.yml`.

This feature generates a timestamp in the
[ISO 8601 format](https://www.iso.org/iso-8601-date-and-time-format.html) for each line in the CI/CD log.
With CI/CD log timestamps, you can identify the duration of a specific section in the CI/CD job.

For CI/CD jobs where `FF_TIMESTAMPS` is enabled,
the size of generated artifacts is bigger by approximately 10 percent.

NOTE:
If `FF_TIMESTMPS` is disabled or not included in `.gitlab-ci.yml`,
the CI/CD log output does not include the timestamp for each log line.

Here's an example pipeline configuration with `FF_TIMESTAMPS` enabled:

```yaml
variables:
  FF_TIMESTAMPS: true

stages:
  - build
  - test
  - deploy
```

Here's an example log output with `FF_TIMESTAMPS` enabled:

![Timestamps for each log line](img/ci_log_timestamp.png)

## Feedback

To provide feedback on this feature prior to GitLab 17.2,
leave a comment on [issue 463391](https://gitlab.com/gitlab-org/gitlab/-/issues/463391).
