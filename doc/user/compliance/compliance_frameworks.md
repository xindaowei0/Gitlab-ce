---
stage: Software Supply Chain Security
group: Compliance
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
title: Compliance frameworks
---

{{< details >}}

- Tier: Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

You can create a compliance framework that is a label to identify that your project has certain compliance
requirements or needs additional oversight.

In the Ultimate tier, the compliance framework can optionally enforce
[compliance pipeline configuration](compliance_pipelines.md) and
[security policies](../application_security/policies/_index.md#scope) to the projects on which it is applied.

Compliance frameworks are created on top-level groups. If a project is moved outside of its existing top-level group,
its frameworks are removed.

You can apply up to 20 compliance frameworks to each project.

For a click-through demo, see [Compliance frameworks](https://gitlab.navattic.com/compliance).
<!-- Demo published on 2025-01-27 -->

## Prerequisites

- To create, edit, and delete compliance frameworks, users must have either:
  - The Owner role for the top-level group.
  - Be assigned a [custom role](../custom_roles/_index.md) with the `admin_compliance_framework`
    [custom permission](../custom_roles/abilities.md#compliance-management).
- To add or remove a compliance framework to or from a project, the group to which the project belongs must have a
  compliance framework.

## Create, edit, or delete a compliance framework

You can create, edit, or delete a compliance framework from a compliance framework report. For more information, see:

- [Create a new compliance framework](compliance_center/compliance_frameworks_report.md#create-a-new-compliance-framework).
- [Edit a compliance framework](compliance_center/compliance_frameworks_report.md#edit-a-compliance-framework).
- [Delete a compliance framework](compliance_center/compliance_frameworks_report.md#delete-a-compliance-framework).

You can create, edit, or delete a compliance framework from a compliance projects report. For more information, see:

- [Create a new compliance framework](compliance_center/compliance_projects_report.md#create-a-new-compliance-framework).
- [Edit a compliance framework](compliance_center/compliance_projects_report.md#edit-a-compliance-framework).
- [Delete a compliance framework](compliance_center/compliance_projects_report.md#delete-a-compliance-framework).

Subgroups and projects have access to all compliance frameworks created on their top-level group. However, compliance frameworks cannot be created, edited,
or deleted at the subgroup or project level. Project owners can choose a framework to apply to their projects.

## Apply a compliance framework to a project

{{< history >}}

- Assigning multiple compliance frameworks [introduced](https://gitlab.com/groups/gitlab-org/-/epics/13294) in GitLab 17.3.

{{< /history >}}

You can apply multiple compliance frameworks to a project but cannot apply compliance frameworks to projects in personal namespaces.

To apply a compliance framework to a project, apply the compliance framework through the
[Compliance projects report](compliance_center/compliance_projects_report.md#apply-a-compliance-framework-to-projects-in-a-group).

You can use the [GraphQL API](../../api/graphql/reference/_index.md#mutationprojectupdatecomplianceframeworks) to apply one or many
compliance frameworks to a project.

If you create compliance frameworks on subgroups with GraphQL, the framework is created on the root ancestor if the user
has the correct permissions. The GitLab UI presents a read-only view to discourage this behavior.

## Default compliance frameworks

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/issues/375036) in GitLab 15.6.

{{< /history >}}

Group owners can set a default compliance framework. The default framework is applied to all the new and imported
projects that are created in that group. It does not affect the framework applied to the existing projects. The
default framework cannot be deleted.

A compliance framework that is set to default has a **default** label.

### Set and remove a default by using the compliance center

To set as default (or remove the default) from [compliance projects report](compliance_center/compliance_projects_report.md):

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Projects** tab.
1. Hover over a compliance framework, select the **Edit Framework** tab.
1. Select **Set as default**.
1. Select **Save changes**.

To set as default (or remove the default) from [compliance framework report](compliance_center/compliance_frameworks_report.md):

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Frameworks** tab.
1. Hover over a compliance framework, select the **Edit Framework** tab.
1. Select **Set as default**.
1. Select **Save changes**.

## Remove a compliance framework from a project

To remove a compliance framework from one or multiple project in a group, remove the compliance framework through the
[Compliance projects report](compliance_center/compliance_projects_report.md#remove-a-compliance-framework-from-projects-in-a-group).

## Import and export compliance frameworks

{{< history >}}

- [Introduced](https://gitlab.com/groups/gitlab-org/-/epics/16499) in GitLab 17.11.

{{< /history >}}

Download existing compliance frameworks as JSON files and upload new frameworks from JSON templates.

A library of JSON templates is available from the
[Compliance Adherence Templates](https://gitlab.com/gitlab-org/software-supply-chain-security/compliance/engineering/compliance-adherence-templates) project.
Use these templates to quickly adopt predefined compliance frameworks.

### Export a compliance framework as a JSON file

With this feature, you can share and back up compliance frameworks.

To export a compliance framework from the compliance center:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Frameworks** tab.
1. Locate the compliance framework you wish to export.
1. Select the vertical ellipsis ({{< icon name="ellipsis_v" >}}).
1. Select **Export as JSON file**.

The JSON file is downloaded to your local system.

### Import a compliance framework from a JSON file

With this feature, you can use shared or backed up compliance frameworks.

To import a compliance framework by using a JSON template:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Frameworks** tab.
1. Select **New framework**.
1. Select **Import framework**.
1. In the dialog that appears, select the JSON file from your local system.

If the import is successful, the new compliance framework appears in the list. Any errors are displayed for correction.

## Requirements

{{< details >}}

- Tier: Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

{{< history >}}

- [Introduced](https://gitlab.com/gitlab-org/gitlab/-/merge_requests/186525) in GitLab 17.11 [with a flag](../../administration/feature_flags.md) named `enable_standards_adherence_dashboard_v2`. Disabled by default.

{{< /history >}}

In GitLab Ultimate, you can define specific **requirements** for a compliance framework. Requirements are made up of one or more **controls**, which are checks against the configuration or behavior of projects that are assigned the framework. There is maximum of 5 controls per requirement.

### Controls

Each control includes logic that GitLab uses during scheduled or triggered scans to evaluate a project's adherence. For more details on how adherence is tracked, see [Compliance status report](compliance_center/compliance_status_report.md).

#### GitLab controls

The following controls are available to use in framework requirements:

# GitLab Compliance Controls

This table documents all available controls that can be used in GitLab compliance frameworks. Controls are checks against the configuration or behavior of projects that are assigned to a compliance framework.

| Name | ID | Description | Documentation Link |
|------|----|-----------|--------------------|
| SAST Running | scanner_sast_running | Ensures Static Application Security Testing (SAST) is configured and running in the project pipelines. | [SAST Configuration](https://docs.gitlab.com/ee/user/application_security/sast/) |
| At least two approvals | minimum_approvals_required_2 | Enforces that merge requests require at least two approvals before merging. | [Merge Request Approvals](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/) |
| Author approved merge request | merge_request_prevent_author_approval | Prevents the author of a merge request from approving their own changes. | [Merge Request Approvals](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/#prevent-approval-by-author) |
| Committers approved merge request | merge_request_prevent_committers_approval | Prevents users who have committed to a merge request from approving it. | [Merge Request Approvals](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/#prevent-approvals-by-users-who-add-commits) |
| Internal visibility is forbidden | project_visibility_not_internal | Ensures projects are not set to internal visibility. | [Project Visibility](https://docs.gitlab.com/ee/user/public_access/) |
| Default branch protected | default_branch_protected | Ensures the default branch has protection rules enabled. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Auth SSO Enabled | auth_sso_enabled | Ensures Single Sign-On (SSO) authentication is enabled for the project. | [SSO for GitLab.com Groups](https://docs.gitlab.com/ee/user/group/saml_sso/) |
| Secret Detection Running | scanner_secret_detection_running | Ensures secret detection scanning is configured and running in the project pipelines. | [Secret Detection](https://docs.gitlab.com/ee/user/application_security/secret_detection/) |
| Dependency Scanning Running | scanner_dep_scanning_running | Ensures dependency scanning is configured and running in the project pipelines. | [Dependency Scanning](https://docs.gitlab.com/ee/user/application_security/dependency_scanning/) |
| Container Scanning Running | scanner_container_scanning_running | Ensures container scanning is configured and running in the project pipelines. | [Container Scanning](https://docs.gitlab.com/ee/user/application_security/container_scanning/) |
| License Compliance Running | scanner_license_compliance_running | Ensures license compliance scanning is configured and running in the project pipelines. | [License Compliance](https://docs.gitlab.com/ee/user/compliance/license_compliance/) |
| DAST Running | scanner_dast_running | Ensures Dynamic Application Security Testing (DAST) is configured and running in the project pipelines. | [DAST Configuration](https://docs.gitlab.com/ee/user/application_security/dast/) |
| API Security Running | scanner_api_security_running | Ensures API security scanning is configured and running in the project pipelines. | [API Security](https://docs.gitlab.com/ee/user/application_security/api_security/) |
| Fuzz Testing Running | scanner_fuzz_testing_running | Ensures fuzz testing is configured and running in the project pipelines. | [Fuzz Testing](https://docs.gitlab.com/ee/user/application_security/coverage_fuzzing/) |
| Code Quality Running | scanner_code_quality_running | Ensures code quality scanning is configured and running in the project pipelines. | [Code Quality](https://docs.gitlab.com/ee/user/project/merge_requests/code_quality/) |
| IaC Scanning Running | scanner_iac_running | Ensures Infrastructure as Code (IaC) scanning is configured and running in the project pipelines. | [IaC Security](https://docs.gitlab.com/ee/user/application_security/iac_scanning/) |
| Code Changes Requires Code Owners | code_changes_requires_code_owners | Ensures code changes require approval from code owners. | [Code Owners](https://docs.gitlab.com/ee/user/project/code_owners/) |
| Reset Approvals on Push | reset_approvals_on_push | Ensures approvals are reset when new commits are pushed to the merge request. | [Reset Approvals on Push](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/settings.html#reset-approvals-on-push) |
| Status Checks Required | status_checks_required | Ensures status checks must pass before merging is allowed. | [Status Checks](https://docs.gitlab.com/ee/user/project/merge_requests/status_checks/) |
| Require Branch Up to Date | require_branch_up_to_date | Ensures the source branch is up to date with the target branch before merging. | [Merge Requests](https://docs.gitlab.com/ee/user/project/merge_requests/methods/) |
| Resolve Discussions Required | resolve_discussions_required | Ensures all discussions must be resolved before merging is allowed. | [Resolve Discussions](https://docs.gitlab.com/ee/user/discussions/) |
| Require Linear History | require_linear_history | Ensures a linear commit history by forbidding merge commits. | [Merge Request Fast-forward Merges](https://docs.gitlab.com/ee/user/project/merge_requests/methods/#fast-forward-merge) |
| Restrict Push/Merge Access | restrict_push_merge_access | Restricts who can push to or merge into protected branches. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Force Push Disabled | force_push_disabled | Prevents force pushing to repositories. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Terraform Enabled | terraform_enabled | Ensures Terraform integration is enabled for the project. | [Terraform in GitLab](https://docs.gitlab.com/ee/user/infrastructure/terraform_state/) |
| Version Control Enabled | version_control_enabled | Ensures version control functionality is enabled for the project. | [Git in GitLab](https://docs.gitlab.com/ee/topics/git/) |
| Issue Tracking Enabled | issue_tracking_enabled | Ensures issue tracking functionality is enabled for the project. | [GitLab Issues](https://docs.gitlab.com/ee/user/project/issues/) |
| Stale Branch Cleanup Enabled | stale_branch_cleanup_enabled | Ensures automatic cleanup of stale branches is enabled. | [Deleting Branches](https://docs.gitlab.com/ee/user/project/repository/branches/) |
| Branch Deletion Disabled | branch_deletion_disabled | Prevents deletion of branches. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Review and Archive Stale Repositories | review_and_archive_stale_repos | Ensures stale repositories are reviewed and archived. | [Archiving Projects](https://docs.gitlab.com/ee/user/project/settings/#archiving-a-project) |
| Review and Remove Inactive Users | review_and_remove_inactive_users | Ensures inactive users are reviewed and removed. | [Managing Users](https://docs.gitlab.com/ee/administration/admin_area/index.html#users) |
| Minimum Number of Admins | minimum_number_of_admins | Ensures a minimum number of administrators are assigned to the project. | [Project Members](https://docs.gitlab.com/ee/user/project/members/) |
| Require MFA for Contributors | require_mfa_for_contributors | Ensures contributors have Multi-Factor Authentication enabled. | [MFA for Contributors](https://docs.gitlab.com/ee/user/profile/account/two_factor_authentication.html) |
| Require MFA at Org Level | require_mfa_at_org_level | Ensures Multi-Factor Authentication is required at the organization level. | [Group-level MFA Enforcement](https://docs.gitlab.com/ee/user/group/settings/#require-two-factor-authentication) |
| Ensure 2 Admins per Repository | ensure_2_admins_per_repo | Ensures at least two administrators are assigned to each repository. | [Project Members](https://docs.gitlab.com/ee/user/project/members/) |
| Strict Permission for Repository | strict_permissions_for_repo | Ensures strict permissions are set for repository access. | [Project Members Permissions](https://docs.gitlab.com/ee/user/permissions.html) |
| Secure Webhooks | secure_webhooks | Ensures webhooks are securely configured. | [Webhooks](https://docs.gitlab.com/ee/user/project/integrations/webhooks.html) |
| Restricted Build Access | restricted_build_access | Restricts access to build artifacts and pipeline outputs. | [Pipeline Security](https://docs.gitlab.com/ee/ci/pipelines/settings.html) |
| Gitlab License Level Ultimate | gitlab_license_level_ultimate | Ensures the GitLab instance is using an Ultimate license level. | [GitLab Licensing](https://about.gitlab.com/pricing/feature-comparison/) |
| Status Page Configured | status_page_configured | Ensures a status page is configured for the project. | [Status Page](https://docs.gitlab.com/ee/operations/incident_management/status_page.html) |
| Has Valid Ci Config | has_valid_ci_config | Ensures the project has a valid CI/CD configuration. | [CI/CD Pipeline Configuration](https://docs.gitlab.com/ee/ci/yaml/) |
| Error Tracking Enabled | error_tracking_enabled | Ensures error tracking is enabled for the project. | [Error Tracking](https://docs.gitlab.com/ee/operations/error_tracking.html) |
| Default Branch Users Can Push | default_branch_users_can_push | Controls whether users can push directly to the default branch. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Default Branch Protected From Direct Push | default_branch_protected_from_direct_push | Prevents direct pushes to the default branch. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Push Protection Enabled | push_protection_enabled | Ensures push protection is enabled for sensitive files. | [Push Rules](https://docs.gitlab.com/ee/user/project/repository/push_rules.html) |
| Project Marked For Deletion | project_marked_for_deletion | Checks if project is marked for deletion (false is compliant). | [Project Settings](https://docs.gitlab.com/ee/user/project/settings/#deleting-a-project) |
| Project Archived | project_archived | Checks if project is archived (typically false is compliant). | [Archiving Projects](https://docs.gitlab.com/ee/user/project/settings/#archiving-a-project) |
| Default Branch Users Can Merge | default_branch_users_can_merge | Controls whether users can merge changes to the default branch. | [Protected Branches](https://docs.gitlab.com/ee/user/project/protected_branches/) |
| Merge Request Commit Reset Approvals | merge_request_commit_reset_approvals | Ensures new commits to merge requests reset approvals. | [Reset Approvals on Push](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/settings.html#reset-approvals-on-push) |
| Project Visibility Not Public | project_visibility_not_public | Ensures projects are not set to public visibility. | [Project Visibility](https://docs.gitlab.com/ee/user/public_access/) |
| Package Hunter No Findings Untriaged | package_hunter_no_findings_untriaged | Ensures all package hunter findings are triaged. | [Package Hunter](https://docs.gitlab.com/ee/user/application_security/package_hunter/) |
| Project Pipelines Not Public | project_pipelines_not_public | Ensures project pipelines are not publicly visible. | [Pipeline Settings](https://docs.gitlab.com/ee/ci/pipelines/settings.html) |
| Vulnerabilities SLO Days Over Threshold | vulnerabilities_slo_days_over_threshold | Ensures vulnerabilities are addressed within SLO thresholds. | [Vulnerability Management](https://docs.gitlab.com/ee/user/application_security/vulnerabilities/) |
| Merge Requests Approval Rules Prevent Editing | merge_requests_approval_rules_prevent_editing | Prevents editing of merge request approval rules. | [Merge Request Approvals Settings](https://docs.gitlab.com/ee/user/project/merge_requests/approvals/settings.html) |
| Project User Defined Variables Restricted To Maintainers | project_user_defined_variables_restricted_to_maintainers | Restricts creation of project variables to maintainers only. | [Project CI/CD Variables](https://docs.gitlab.com/ee/ci/variables/#prevent-adding-of-cicd-variables-from-non-maintainers) |
| Merge Requests Require Code Owner Approval | merge_requests_require_code_owner_approval | Ensures merge requests require approval from code owners. | [Code Owners](https://docs.gitlab.com/ee/user/project/code_owners/) |
| CICD Job Token Scope Enabled | cicd_job_token_scope_enabled | Ensures CI/CD job token scope restrictions are enabled. | [CI/CD Job Token](https://docs.gitlab.com/ee/ci/jobs/ci_job_token.html) |

#### External controls

External controls are API calls to external systems that request the status of an external control or requirement.

You can create a external control that sends data to third-party tools.

When the [compliance scans](compliance_center/compliance_status_report.md#scan-timing-and-triggers) are run, GitLab sends a notification. The users or automated workflows can then update the status of control from outside of GitLab.

With this integration, you can integrate with third-party workflow tools, like ServiceNow, or the custom tool of your choice. The third-party tool
responds with an associated status. This status is then displayed in the [Compliance status report](compliance_center/compliance_status_report.md).

You can configure external controls for each individual project. External controls are not shared between projects.
Status checks fail if an external control stays in the pending state for more than six hours.

##### Add external controls

To add an external control when creating or editing a framework:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Frameworks** tab.
1. Select **New framework** or edit an existing one.
1. In the **Requirements** section, select **New requirement**.
1. Select **Add an external control**.
1. In the feilds edit **External URL** and **HMAC shared secret**.
1. Select **Save changes to the framework** to save the requirment.

##### External control lifecycle

External controls have an **asynchronous** workflow. [Compliance scans](compliance_center/compliance_status_report.md#scan-timing-and-triggers) emit a payload to an external service whenever.

```mermaid
sequenceDiagram
    [GitLab->>+External service: Requirement payload
    External service-->>-GitLab: Control response
    Note over External service,GitLab: Response includes SHA at HEAD
```

When the payload is received, the external service can then run any required processes before posting its response back to the merge request using the REST API.

External controls have the following states:

- `pending` - The default state. No response has been received from the external service.
- `passed` - A response from the external service has been received and approved by it.
- `failed` - A response from the external service has been received and denied by it.

If something changes outside of GitLab, you can set the status of an external control by using the API. You don't need to wait for a payload to be sent first.

### Add requirements

To add a requirement when creating or editing a framework:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Frameworks** tab.
1. Select **New framework** or edit an existing one.
1. In the **Requirements** section, select **New requirement**.
1. In the popup add **Name** and **Description**.
1. Select **Add a GitLab control** to add more controls.
1. In the control dropdown search and select a control.
1. Select **Save changes to the framework** to save the requirment.

### Edit requirements

To edit a requirement when creating or editing a framework:

1. On the left sidebar, select **Search or go to** and find your group.
1. Select **Secure > Compliance center**.
1. On the page, select the **Frameworks** tab.
1. Select **New framework** or edit an existing one.
1. In the **Requirements** section, select **Action** > **Edit**.
1. In the popup edit **Name** and **Description**.
1. Select **Add a GitLab control** to add more controls.
1. In the control dropdown search and select a control.
1. Select {{< icon name="remove" >}} to remove a control.
1. Select **Save changes to the framework** to save the requirment.
