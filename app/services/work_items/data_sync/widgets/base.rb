# frozen_string_literal: true

module WorkItems
  module DataSync
    module Widgets
      class Base
        attr_reader :work_item, :target_work_item, :current_user

        def initialize(work_item:, target_work_item:, current_user:)
          @work_item = work_item
          @target_work_item = target_work_item
          @current_user = current_user
        end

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
      end
    end
  end
end
