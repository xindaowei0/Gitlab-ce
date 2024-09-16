# frozen_string_literal: true

module WorkItems
  module DataSync
    class BaseService < ::BaseContainerService
      attr_reader :work_item, :new_work_item, :target_namespace, :current_user

      # work_item - original work item
      # target_namespace - ProjectNamespace(not Project) or Group
      def initialize(work_item:, target_namespace:, current_user: nil)
        @work_item = work_item
        @target_namespace = target_namespace
        @current_user = current_user

        super(container: target_namespace, current_user: current_user, params: {})
      end

      def execute
        verify_work_item_action_permission!

        ::ApplicationRecord.transaction do
          @new_work_item = data_sync_action
        end

        new_work_item
      end

      private

      def verify_work_item_action_permission!; end

      def data_sync_action; end
    end
  end
end
