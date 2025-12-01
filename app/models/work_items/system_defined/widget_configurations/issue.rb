module WorkItems
  module SystemDefined
    module WidgetConfigurations
      module Issue
        WIDGETS = %i[
          assignees
          award_emoji
          crm_contacts
          current_user_todos
          custom_fields
          description
          designs
          development
          email_participants
          error_tracking
          health_status
          hierarchy
          iteration
          labels
          linked_items
          milestone
          notes
          notifications
          participants
          start_and_due_date
          time_tracking
          vulnerabilities
          linked_resources
          weight
          status
        ].freeze

        WIDGET_OPTIONS = {
          weight: { editable: true, rollup: false }
        }.freeze
      end
    end
  end
end
