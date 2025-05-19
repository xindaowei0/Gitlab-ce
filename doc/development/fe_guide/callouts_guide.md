---
stage: none
group: unassigned
info: Any user with at least the Maintainer role can merge updates to this content. For details, see https://docs.gitlab.com/ee/development/development_processes.html#development-guidelines-review.
title: Callouts
---

Callouts is a mechanism to display notifications to the users (usually in the form of [Alerts](https://design.gitlab.com/components/alert)), in a way that the notification can be dismissed by a user, and stay dismissed for them for a predefined duration. That dismissal would be persistent across page loads and different user devices.

## Types of callout context

Callouts can be displayed to a user without context, regardless of where they are in the application. For example, a notification that the user's namespace is running out of storage. Dismissing that callout would be effective for the particular user across the whole GitLab instance, no matter in which context they saw the callout.

Otherwise callouts can be displayed to a certain user and have a particular context, like a group or a project context. For example, group owners are notified that they are running out of available seats. Dismissing that callout would be effective for the particular user only in this context, while they would still see the same notification in other contexts. 

## Callout IDs

Callouts use unique names to identify them, and a unique value to store dismissals data. For example:

```ruby
amazing_alert: 42,
```

Here `amazing_alert` is the callout ID, and `42` is a unique number to be used to register dismissals in the database.

To create a new callout ID — add a new enum record to a relevant context type registry file, using a unique name and a sequential enum value: 

- no context: `app/models/users/callout.rb`

- group context: `app/models/users/group_callout.rb`

- project context: `app/models/users/project_callout.rb`

**NOTE:** do not reuse old enum values, as it may lead to false-positive dismissals. Instead create new sequential number.

## Backend-rendered callouts

This section describes using callouts when they are rendered on the server in views, partials, or components.

### Dismissing the callouts on the client side

JavaScript helpers for callouts rely on certain selectors and data attributes to be present on the HTML of the alert, to properly call dismissal API endpoints, and hide the callout runtime. The wrapper of the alert needs to have a `.js-persistent-callout` CSS class, and the following data-attributes:

```javascript
{
  featureId,        // Unique callout ID
  dismissEndpoint,  // Dismiss endpoint, unique for each callout context type
  groupId,          // optional, required for group context
  projectId,        // optional, required for project context
  deferLinks,       // optional, allows executing certain action alongside the dismiss
}
```

#### Defining the dismiss endpoint

For the JS to properly register the dismissal — apart from the `featureId`, we need to provide the `dismissEndpoint` URL, different for each context. Here are path helpers to use for each context:

- no context: `callouts_path`

- group context: `group_callouts_path`

- project context: `project_callouts_path`

### Detecting the dismissal on the server side

Usually before rendering the callout, we check if it has been dismissed. `User` model on the Backend has helpers to detect dismissals in different contexts:

- no context: `user.dismissed_callout?(feature_name:, ignore_dismissal_earlier_than: nil)`

- group context: `user.dismissed_callout_for_group?(feature_name:, group:, ignore_dismissal_earlier_than: nil)`

- project context: `user.dismissed_callout_for_project?(feature_name:, project:, ignore_dismissal_earlier_than: nil)`

#### Setting expiration for dismissals using `ignore_dismissal_earlier_than` parameter

Some callouts can be displayed once and after the dismissal should never appear again. Others need to pop-up repeatedly, even if dismissed.

Without the `ignore_dismissal_earlier_than` parameter callout dismissals will stay effective indefinitely. Once the user has dismissed the callout — it would stay dismissed.

If we pass `ignore_dismissal_earlier_than` a value, for example `30.days.ago` — the dismissed callout would re-appear after this duration.

**NOTE:** expired or deprecated dismissals are not automatically removed from the database. This parameter only checks if the callout has been dismissed within the defined period.

### Example usage

Here's an example `.haml` file:

```haml
- return if amazing_alert_callout_dismissed?(group)

= render Pajamas::AlertComponent.new(title: s_('AmazingAlert|Amazing title'),
  variant: :warning,
  alert_options: { class: 'js-persistent-callout', data: amazing_alert_callout_data(group) }) do |c|
  - c.with_body do
    = s_('AmazingAlert|This is an amazing alert body.')

```

With a corresponding `.rb` helper:

```ruby
# frozen_string_literal: true

module AmazingAlertHelper
  def amazing_alert_callout_dismissed?(group)
    user_dismissed_for_group("amazing_alert", group.root_ancestor, 30.days.ago)
  end

  def amazing_alert_callout_data(group)
    {
      feature_id: "amazing_alert",
      dismiss_endpoint: group_callouts_path,
      group_id: group.root_ancestor.id
    }
  end
end

```
