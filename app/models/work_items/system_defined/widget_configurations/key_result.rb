module WorkItems
  module SystemDefined
    module WidgetConfigurations
      module KeyResult
        WIDGETS = %i[
          assignees
          award_emoji
          current_user_todos
          custom_fields
          description
          health_status
          hierarchy
          labels
          linked_items
          notes
          notifications
          participants
          start_and_due_date
          progress
        ].freeze

        WIDGET_OPTIONS = {}.freeze
      end
    end
  end
end
