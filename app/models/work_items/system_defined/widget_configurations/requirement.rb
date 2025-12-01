module WorkItems
  module SystemDefined
    module WidgetConfigurations
      module Requirement
        WIDGETS = %i[
          award_emoji
          current_user_todos
          custom_fields
          description
          linked_items
          notes
          notifications
          participants
          requirement_legacy
          verification_status
          test_reports
          time_tracking
        ].freeze

        WIDGET_OPTIONS = {}.freeze
      end
    end
  end
end
