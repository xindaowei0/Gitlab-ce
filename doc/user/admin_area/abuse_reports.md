---
type: reference, howto
---

# Abuse reports

View and resolve abuse reports from GitLab users.

Admins can view abuse reports in the admin area and are able to
resolve the reports by removing the reported user, blocking the reported user, or removing the report.

## Reporting abuse

To find out more about reporting abuse, see [abuse reports user documentation](../abuse_reports.md).

## Resolving abuse reports

To access abuse reports, go to **Admin area > Abuse Reports**.

There are 3 ways to resolve an abuse report, with a button for each method:

- Remove user & report: [Deletes the reported user](../profile/account/delete_account.md) from the instance and removes the abuse report from the list.
- Block user: Blocks the reported user from the instance and does not remove the abuse report from the list.
- Remove report: Removes the abuse report from the list and does not restrict the access for the reported user.

![abuse-reports-page-image](img/abuse_reports_page.png)

## Blocked users

Blocking a user will not remove the abuse report from the list.

Instead, the block button will be disabled and explain that the user is "Already blocked".
You are still able to remove the user and/or report if necessary.

![abuse-report-blocked-user-image](img/abuse_report_blocked_user.png)

<!-- ## Troubleshooting

Include any troubleshooting steps that you can foresee. If you know beforehand what issues
one might have when setting this up, or when something is changed, or on upgrading, it's
important to describe those, too. Think of things that may go wrong and include them here.
This is important to minimize requests for support, and to avoid doc comments with
questions that you know someone might ask.

Each scenario can be a third-level heading, e.g. `### Getting error message X`.
If you have none to add when creating a doc, leave this section in place
but commented out to help encourage others to add to it in the future. -->
