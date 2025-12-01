module WorkItems
  module SystemDefined
    module WidgetConfigurations
      module Objective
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
          milestone
          notes
          notifications
          participants
          progress
        ].freeze

        WIDGET_OPTIONS = {}.freeze
      end
    end
  end
end
