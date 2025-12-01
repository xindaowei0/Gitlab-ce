module WorkItems
  module SystemDefined
    module WidgetConfigurations
      module Ticket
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
          weight
        ].freeze

        WIDGET_OPTIONS = {
          weight: { editable: true, rollup: false }
        }.freeze
      end
    end
  end
end
