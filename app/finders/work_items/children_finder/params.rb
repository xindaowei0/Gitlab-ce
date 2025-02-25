# frozen_string_literal: true

module WorkItems
  class ChildrenFinder
    class Params < IssuableFinder::Params
      extend ::Gitlab::Utils::Override

      def parent_issuable
        return unless work_item_parent_id.present?

        work_item = WorkItem.find(work_item_parent_id)
        work_item = nil unless Ability.allowed?(current_user, :read_work_item, work_item)

        work_item
      end
      strong_memoize_attr :parent_issuable

      def work_item_parent_id
        params[:work_item_parent_id]
      end

      override :parent
      def parent
        parent_issuable
      end
    end
  end
end
