---
stage: AI-powered
group: Duo Chat
info: To determine the technical writer assigned to the Stage/Group associated with this page, see https://handbook.gitlab.com/handbook/product/ux/technical-writing/#assignments
---

# GitLab Duo Chat troubleshooting

When working with GitLab Duo Chat, you might encounter the following issues.

## The **GitLab Duo Chat** button is not displayed

If the button is not visible in the upper-right of the UI,
ensure GitLab Duo Chat [is enabled](turn_on_off.md).

The **GitLab Duo Chat** button is not displayed on personal projects,
as well as
[groups and projects with GitLab Duo features disabled](turn_on_off.md).

After you enable GitLab Duo Chat, it might take a few minutes for the
button to appear.

## `Error M2000`

You might get an error that states `
I'm sorry, I couldn't find any documentation to answer your question. Error code: M2000`.

This error occurs when Duo Chat is unable to find relevant documentation to answer your question. This can happen if the search query does not match any available documents or if there is an issue with the document search functionality.

## `Error M3002`

You might get an error that states `I am sorry, I cannot access the resource you are asking about. A group or project owner has disabled Duo features in this group or project. Error code: M3002`

This error occurs when you ask about resources that do have
GitLab Duo [disabled](turn_on_off.md).

If any of the settings are not enabled, information about resources
(like issues, epics, and merge requests) in the group or project
cannot be processed by GitLab Duo Chat.

## `Error M3003`

You might get an error that states `I'm sorry, I can't give you a response. The resources you're asking about either don't exist, or you don't have access to them. Error code: M3003`

This error occurs when you ask GitLab Duo Chat about resources you don't have access to,
or about resources that do not exist.

Try again, asking about resources you have access to.

## `Error M3004`

You might get an error that states `I'm sorry, I can't give you a response. You do not have access to GitLab Duo Chat. Error code: M3004`

This error occurs when a user tries to access GitLab Duo Chat but does not have the necessary permissions.

Ensure you have the appropriate permissions to use GitLab Duo Chat.

## `Error M4000`

You might get an error that states `
I'm sorry, I couldn't provide a response. Please try again. Error code: M4000`.

This error occurs when an unexpected issue arises during the processing of a slash command request. Please try your request again. If the problem persists, ensure that the syntax of your command is correct.

## `Error M4001`

You might get an error that states `
I'm sorry, I couldn't provide a response. Please try again. Error code: M4001`.

This error occurs when there is an issue while identifying a resource with a tool. Please try your request again.

## `Error M4002`

You might get an error that states `
I'm sorry, I couldn't provide a response. Please try again. Error code: M4002`.

This error occurs when there is an issue while using the CI editing assistant tool. Please try your request again.

## `Error M5000`

You might get an error that states `
I'm sorry, I couldn't provide a response. Please try again. Error code: M5000`.

This error occurs when there is an issue while processing the content related to a resource. Please try your request again.

## `Error A1000`

You might get an error that states `
I'm sorry, I couldn't respond in time. Please try again. Error code: A1000`.

This error occurs when there is a timeout during processing. Please try your request again.

## `Error A1001`

You might get an error that states `
I'm sorry, I couldn't provide a response. Please try again. Error code: A1001`.

This error occurs when there is a connection error during processing. Please try your request again.

## `Error A6000`

You might get an error that states `
I'm sorry, I couldn't respond in time. Please try a more specific request or enter /clean to start a new chat. Error code: A6000`.

This is a fallback error that occurs when there is a problem with GitLab Duo Chat.
Please try more specific request again, enter `/clean` to start a new chat, or leave feedback to help us improve.
