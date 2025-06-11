---
stage: Security Risk Management
group: Security Insights
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Security scanning results
---

{{< details >}}

- Tier: Free, Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/issues/490334) in GitLab 17.9 [with a flag](../../../administration/feature_flags.md) named `dependency_scanning_for_pipelines_with_cyclonedx_reports`. Disabled by default.
- [Enabled on GitLab.com and GitLab Self-Managed](https://gitlab.com/gitlab-org/gitlab/-/issues/490332) in GitLab 17.9.
- Feature flag `dependency_scanning_for_pipelines_with_cyclonedx_reports` removed in 17.10.

{{< /history >}}

View and act on the results of security scanning in GitLab. By default security scanners
run in the CI/CD pipeline. There are important differences between the results shown, depending on
the pipeline type: branch or merge request.

Default branch
: - Vulnerabilities in the default branch are listed in the vulnerability report. Vulnerability
    records persist until they are [archived](../vulnerability_archival/_index.md), even if the
    vulnerability is no longer detected in the default branch.

Development branch
: - Security issues found in a development (non-default) branch are called
    [findings](../terminology/_index.md#finding). They become vulnerabilities when the branch is
    merged into the default branch.
: - Each enabled security scanner outputs a security report in JSON format as a pipeline artifact.
: - The pipeline's **Security** tab lists all findings detected in the development branch, including
    findings present in the target branch when the development branch was created (Ultimate only).

Merge request
: - The notes about a development branch pipeline also apply to a merge request pipeline.
: - The merge request displays a security widget that provides a summary of the differences between
    the source and target branches. (Ultimate only)

## Branch pipeline

On a branch pipeline, security scanners run in the CI/CD pipeline and output security
reports.

Each security report contains details of all findings detected by the specific security scanner.
You can download these for analysis outside GitLab. You can also view, sort, filter, and change the
status and severity of findings in a pipeline's **Security** tab (Ultimate only).

Findings expire, either when the related CI/CD job artifact expires, or 90 days after the pipeline
is created, even if the related CI/CD job artifacts are locked. Expired findings are not shown in
the pipeline's **Security** tab. To reproduce them, re-run the pipeline.

### Download a security report

You can download a security report, for example to analyze outside GitLab or for archival
purposes.

To download a security report:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Build > Pipelines**.
1. Select the pipeline.
1. Select the **Security** tab.
1. Select **Download results**, then the desired security report.

The selected security report is downloaded to your device.

### Manage source branch findings

{{< details >}}

- Tier: Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

The pipeline's security tab includes a view of all findings. For each finding you can:

- View details of a finding, by selecting its description.
- Change the status or severity of findings.
- Create an issue for a finding.

#### Change status or severity

You can change a finding's status, severity, or both in the pipeline's security tab. Any changes
made here persist when the branch is merged into the default branch.

Prerequisites:

- You must have at least the Maintainer role for the project or the `admin_vulnerability` custom
  permission.

To change the status and severity of findings:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Build > Pipelines**.
1. Select the pipeline.
1. Select the **Security** tab.
1. In the finding report:

     1. Select the findings you want to change.

        - To select individual findings, select the checkbox beside each finding.
        - To select all findings on the page, select the checkbox in the table header.

     1. In the **Select action** dropdown list, select either **Change status** or
        **Change severity**.

#### Create an issue

Create an issue to track, document, and manage the remediation work for a finding.

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Build > Pipelines**.
1. Select the pipeline.
1. Select the **Security** tab.
1. Select a finding's description.
1. Select **Create issue**.

An issue is created in the project, with the description copied from the finding's description.

## Merge request security widget

{{< details >}}

- Tier: Ultimate

{{< /details >}}

The merge request displays a security widget that provides a summary of the difference the changes
would make to findings.

For example, consider two pipelines with these scan results:

- The source branch pipeline detects two vulnerabilities identified as `V1` and `V2`.
- The target branch pipeline detects two vulnerabilities identified as `V1` and `V3`.
- `V2` appears on the merge request widget as "added".
- `V3` appears on the merge request widget as "fixed".
- `V1` exists on both branches and is not shown on the merge request widget.

To show the differences between the source branch and the target branch, security reports from both
are required. The 10 most recent pipelines for the commit when the feature branch was created from
the target branch are checked for a security report. If one can't be found in the 10 most recent
pipelines then all findings are listed as new. Before enabling security scanning in merge requests
you should ensure that security scanning is enabled for the default branch. It takes some time after
the CI/CD pipeline has run to process the security reports, so there may be a delay until the
security widget is shown.

### View security widget

View the merge request security widget to see the difference the changes would make to findings.

To view the security widget:

1. On the left sidebar, select **Search or go to** and find your project.
1. Select **Merge requests**.
1. Select a merge request.

The security widget is shown on the merge request **Overview** tab. For each security report type,
the widget displays the first 25 added and 25 fixed findings, sorted by severity.

To see the details for each security report type, select **Show details**
({{< icon name="chevron-down" >}}). To see all findings on the source branch of the merge request,
select **View all pipeline findings**.

![Security scanning results in a merge request](img/mr_security_widget_v18_1.png)

## Troubleshooting

When working with security scanning, you might encounter the following issues.

### Dismissed vulnerabilities are visible in MR security widget

When viewing the security widget in a merge request you might sometimes see dismissed
vulnerabilities are still listed.

No solution is yet available for this issue. For details, see
[issue 411235](https://gitlab.com/gitlab-org/gitlab/-/issues/411235).

### Report parsing and scan ingestion errors

{{< alert type="note" >}}

These steps are to be used by GitLab Support to reproduce such errors.

{{< /alert >}}

Some security scans may result in errors in the **Security** tab of the pipeline related to report parsing or scan ingestion. If it is not possible to get a copy of the project from the user, you can reproduce the error using the report generated from the scan.

To recreate the error:

1. Obtain a copy of the report from the user. In this example, `gl-sast-report.json`.
1. Create a project.
1. Commit the report to the repository.
1. Add your `.gitlab-ci.yml` file and have the report as an artifact in a job.

   For example, to reproduce an error caused by a SAST job:

   ```yaml
   sample-job:
     script:
       - echo "Testing report"
     artifacts:
       reports:
         sast: gl-sast-report.json
   ```

1. After the pipeline completes, check the content of the pipeline's **Security** tab for errors.

You can replace `sast: gl-sast-report.json` with the respective [`artifacts:reports`](../../../ci/yaml/_index.md#artifactsreports) type and the correct JSON report filename depending on the scan that generated the report.
