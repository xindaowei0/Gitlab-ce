module WorkItems
  module SystemDefined
    module WidgetConfigurations
      module Epic
        WIDGETS = %i[
          assignees
          award_emoji
          color
          current_user_todos
          custom_fields
          description
          health_status
          hierarchy
          labels
          linked_items
          milestone
          notes
          notifications
          participants
          start_and_due_date
          verification_status
          time_tracking
          weight
        ].freeze

        WIDGET_OPTIONS = {
          weight: { editable: false, rollup: true }
        }.freeze
      end
    end
  end
end
