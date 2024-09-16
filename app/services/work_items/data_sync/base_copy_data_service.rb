# frozen_string_literal: true

module WorkItems
  module DataSync
    class BaseCopyDataService < BaseService
      def initialize(work_item:, target_namespace:, target_work_item_type:, current_user: nil, overwritten_params: {})
        @work_item = work_item
        @target_container = target_namespace
        @current_user = current_user

        super(work_item: work_item, target_namespace: target_namespace, current_user: current_user)

        @params = {
          id: nil,
          iid: nil,
          title: work_item.title,
          work_item_type: target_work_item_type,
          relative_position: relative_position,
          author: work_item.author,
          project_id: project&.id,
          namespace_id: target_namespace.id,
          imported_from: :none
        }.merge(overwritten_params)
      end

      def execute
        # Skip creation of system notes for existing attributes of the issue. The system notes of the old
        # issue are copied over so we don't want to end up with duplicate notes.
        create_result = ::WorkItems::CreateService.new(
          container: container,
          current_user: current_user,
          params: params,
          perform_spam_check: false
        ).execute(skip_system_notes: true)

        new_work_item = create_result[:work_item]

        raise MoveError, create_result.errors.join(', ') if create_result.error? && new_work_item.blank?

        new_work_item.widgets.each do |widget|
          widget.class.data_handling_class&.new(
            work_item: work_item, target_work_item: new_work_item, current_user: current_user
          )&.copy
        end

        new_work_item.save!

        new_work_item
      end

      private

      def relative_position
        return if work_item.namespace.root_ancestor.id != target_namespace.root_ancestor.id

        work_item.relative_position
      end
    end
  end
end
