# frozen_string_literal: true

# Experiment to use the InOperatorOptimization query for work items.
module WorkItems
  module Optimized
    class WorkItemsFinder < ::WorkItems::WorkItemsFinder
      SUPPORTED_PARAMS = %i[milestone_id state group_id author_id closed_by_id confidential sort iids
        include_descendants include_ancestors exclude_projects issue_types lookahead].freeze

      SUPPORTED_SORT_OPTIONS = %w[created_asc created_desc updated_asc updated_desc closed_at_asc
        closed_at_desc popularity_asc popularity_desc].freeze

      def execute
        items = super
        return items unless use_optimized_query?

        namespaces = filtered_namespaces
        return items if namespaces.nil? || namespaces.empty?

        optimized_in_query(items, namespaces)
      end

      private

      class InOperatorQueryParams
        def initialize(scope:, array_scope:, array_mapping_scope:, finder_query:)
          @array_scope = array_scope
          @array_mapping_scope = array_mapping_scope
          @finder_query = finder_query
          @scope, success = Gitlab::Pagination::Keyset::SimpleOrderBuilder.build(scope)
          raise "incompatible query" unless success

          @order = Gitlab::Pagination::Keyset::Order.extract_keyset_order_object(@scope)
        end

        def preload(*args)
          @preloads = args
          self
        end

        def order_values
          [@order]
        end

        def primary_key
          true
        end

        def loaded?
          false
        end

        def limit(limit_value)
          Gitlab::Pagination::Keyset::InOperatorOptimization::QueryBuilder.new(
            scope: @scope,
            array_scope: @array_scope,
            array_mapping_scope: @array_mapping_scope,
            finder_query: @finder_query
          ).execute.limit(limit_value)
        end

        def apply_cursor_conditions(cursor)
          @scope = @order.apply_cursor_conditions(@scope, cursor)
          self
        end
      end

      def optimized_in_query(items, namespaces)
        # rubocop: disable CodeReuse/ActiveRecord -- we need to provide the customized queries to the query builder
        array_mapping_scope = ->(id_expression) {
          ::WorkItem.where(::WorkItem.arel_table[:namespace_id].eq(id_expression))
        }

        finder_query = if params[:sort].present?
                         ->(_sort_expression, id_expression) {
                           ::WorkItem.where(::WorkItem.arel_table[:id].eq(id_expression))
                         }
                       else
                         ->(id_expression) {
                           ::WorkItem.where(::WorkItem.arel_table[:id].eq(id_expression))
                         }
                       end

        InOperatorQueryParams.new(
          scope: items,
          array_scope: namespaces.select(:id),
          array_mapping_scope: array_mapping_scope,
          finder_query: finder_query
        )
        # rubocop: enable CodeReuse/ActiveRecord -- we need to provide the customized queries to the query builder
      end

      def use_optimized_query?
        return false if params[:group_id].nil?
        return false if Feature.disabled?(:work_items_optimized_in_query, current_user)

        filter_supported? && sorting_supported?
      end
      strong_memoize_attr :use_optimized_query?

      def filter_supported?
        # Filtering on attributes from other tables (e.g. by milestone or labels) doesn't work with the optimized query.
        original_params
          .except(*SUPPORTED_PARAMS)
          .empty?
      end

      def sorting_supported?
        # Sorting on other tables doesn't work with the optimized querys
        return true unless original_params[:sort].present?

        original_params[:sort].to_s.in?(SUPPORTED_SORT_OPTIONS)
      end

      def filtered_namespaces
        if params.group && include_namespace_level_work_items?
          relations = [group_namespaces, project_namespaces].compact
          return if relations.empty?

          return Namespace.from_union(relations, remove_duplicates: false)
        end

        Namespace.id_in(params.projects.map(&:project_namespace_id)) if params.projects
      end

      def by_parent(items)
        return super unless use_optimized_query?

        # The query operator generates its own CTE for namespace filtering issues within the accessible namespaces
        items
      end
    end
  end
end
