# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Base
        attr_reader :work_item, :target_work_item, :current_user

        def initialize(work_item:, target_work_item:, widget:, current_user:, params: {})
          @work_item = work_item
          @target_work_item = target_work_item
          @widget = widget
          @current_user = current_user
          @params = params
        end

        # has to be implemented in the specific widget class or it can be an empty implementation if the widget
        # does not need set any data before work item create
        def before_create; end

        # has to be implemented in the specific widget class or it can be an empty implementation if it does not copy
        # any data after work item is created
        def after_create_copy; end

        # has to be implemented in the specific widget class or it can be an empty implementation if it does not need to
        # cleanup any data on the original work item
        def cleanup; end

        private

        def target_parent
          work_item.project || work_item.group
        end

        def project
          target_parent if target_parent.is_a?(Project)
        end

        def group
          if target_parent.is_a?(Group)
            target_parent
          elsif target_parent&.group && current_user.can?(:read_group, target_parent.group)
            target_parent.group
          end
        end

        def log_error(message)
          Gitlab::AppLogger.error message
        end
      end
    end
  end
end
