module Gitlab
  module Database
    module Aggregation
      # rubocop: disable CodeReuse/ActiveRecord -- requires AR methods to build the keyset pagination conditions
      class GraphqlAggregationConnection < GraphQL::Pagination::Connection

        def has_next_page
          load_nodes
          @has_next_page
        end

        def has_previous_page
          load_nodes
          # If we have skipped any records (offset > 0), a previous page exists.
          @final_offset > 0
        end

        def cursor_for(node)
          load_nodes
          # The cursor is the absolute index: Base Offset + Index in current batch
          # We use object identity (index) to find the node in the current batch.
          batch_index = nodes.index(node)

          raise GraphQL::ExecutionError, "Node not found in current batch" unless batch_index

          encode((@final_offset + batch_index).to_s)
        end

        def nodes
          load_nodes
          @nodes
        end

        private

        def load_nodes
          # Memoize so we don't run the query multiple times for pageInfo + nodes
          return if defined?(@nodes)

          # We block 'last' if 'before' is missing. This prevents us from
          # needing to know the Total Count of the underlying query.
          if last.present? && before.blank?
            raise GraphQL::ExecutionError.new("Argument 'last' can only be used in conjunction with 'before'.")
          end

          current_first = first || (last.blank? ? limit_value : nil)

          start_index = after ? decode_cursor(after) + 1 : 0
          end_index   = before ? decode_cursor(before) : nil

          if end_index
            if current_first
              end_index = [end_index, start_index + current_first].min
            end

            if last
              start_index = [start_index, end_index - last].max
            end

            @final_offset = start_index
            final_limit   = [0, end_index - start_index].max
          else
            @final_offset = start_index
            final_limit   = current_first
          end

          paginated_items = @items.limit(final_limit + 1).offset(@final_offset).to_a

          if paginated_items.size > final_limit
            @has_next_page = true
            # Remove the last element as it's only used for determining the next page
            paginated_items.pop
          else
            @has_next_page = false
          end

          @nodes = paginated_items
        end

        def limit_value
          @limit_value ||= [first, last, max_page_size || GitlabSchema.default_max_page_size].compact.min
        end

        def decode_cursor(cursor)
          value = Integer(decode(cursor))
          raise GraphQL::ExecutionError.new("Invalid cursor provided") if value < 1 
          value
        end
      end
    end
  end
end
