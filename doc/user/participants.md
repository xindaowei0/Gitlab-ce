---
stage: Plan
group: Project Management
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
description: "Users who interacted with GitLab work items and merge requests including authors, assignees, and users who commented, added reactions, or were mentioned."
title: Participants
---

{{< details >}}

- Tier: Free, Premium, Ultimate
- Offering: GitLab.com, GitLab Self-Managed, GitLab Dedicated

{{< /details >}}

Participants are users who interacted with work items and merge requests.
They include authors, assignees, reviewers (for merge requests), and users who commented,
added emoji reactions, or were mentioned in comments or descriptions.

Participants are available for work items (issues, tasks, epics) and merge requests.

## View participants

### For work items (issues, tasks, epics)

To view participants in a work item:

1. On the left sidebar, select **Search or go to** and find your project or group.
   If you've [turned on the new navigation](interface_redesign.md), this field
   is on the top bar.
1. Go to your work item:
   - For issues and tasks: Select **Plan** > **Issues**, then select your work item.
   - For epics: Select **Plan** > **Epics**, then select your epic.
1. On the right sidebar, in the **Participants** section, view all users who
   participated in the work item.

### For merge requests

To view participants in a merge request:

1. On the top bar, select **Search or go to** and find your project.
   If you've [turned on the new navigation](interface_redesign.md), this field is on
   the top bar.
1. Select **Code** > **Merge requests** and find your merge request.
1. On the right sidebar, in the **Participants** section, view all users who
   participated in the merge request.

## Participant visibility and permissions

The participant list is filtered based on the current user's project or group access
permissions:

- **Project/group access required** - Only participants with read permissions to the
  project or group are visible to the current user.
- **Consistent participant display** - All users who interacted with the work item or
  merge request and have project access are shown as participants, providing consistent
  behavior while maintaining access controls.
- **Confidential content access** - Users mentioned in confidential notes appear as
  participants, but access to the confidential content itself requires appropriate
  permissions.
- **Mentions add participants** - Users mentioned with `@username` or group mentions
  like `@team-name` are added as participants if they have project access.

{{< alert type="warning" >}}
Group mentions (like `@team-name`) add all accessible group members as participants.
Be careful when using `@` with common words, as this may unintentionally mention
existing groups.
{{< /alert >}}
