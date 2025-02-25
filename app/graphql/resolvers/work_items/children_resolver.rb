# frozen_string_literal: true

module Resolvers
  module WorkItems
    class ChildrenResolver < BaseResolver
      prepend ::WorkItems::LookAheadPreloads

      type ::Types::WorkItemType.connection_type, null: true

      def resolve_with_lookahead
        return WorkItem.none if object.work_item.nil? || unfiltered_children.empty?

        apply_lookahead(find_children)
      end

      private

      def unfiltered_children
        relation = object.children
        relation = relation.inc_relations_for_permission_check unless use_children_finder? || object.children.loaded?

        relation
      end

      def find_children
        return unfiltered_children unless use_children_finder?

        # We skip the field authorization because is now handled by the finder.
        # When feature flag is removed we can set this option directly in the field instead of doing it here
        @field.skip_type_authorization = [:read_work_item]

        ::WorkItems::ChildrenFinder.new(
          current_user,
          { work_item_parent_id: object.work_item.id, sort: 'relative_position' }
        ).execute
      end

      def use_children_finder?
        Feature.enabled?(:work_item_children_finder, object.work_item.resource_parent)
      end
    end
  end
end
