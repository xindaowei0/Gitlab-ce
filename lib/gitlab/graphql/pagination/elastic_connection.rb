# frozen_string_literal: true

# Make a customized connection type
module Gitlab
  module Graphql
    module Pagination
      class ElasticConnection < GraphQL::Pagination::Connection
        include ::Gitlab::Utils::StrongMemoize
        include ::Gitlab::Graphql::ConnectionCollectionMethods
        prepend ::Gitlab::Graphql::ConnectionRedaction

        def nodes
          @nodes ||= limited_nodes.take(limit_value)
        end

        def has_previous_page
          strong_memoize(:has_previous_page) do
            if after
              true
            elsif last
              limited_nodes

              @previous_item.present?
            else
              false
            end
          end
        end

        def has_next_page
          strong_memoize(:has_next_page) do
            if before
              true
            elsif first
              limited_nodes

              @next_item.present?
            else
              false
            end
          end
        end

        def cursor_for(node)
          encode(items.cursor_for(node).to_json)
        end

        private

        def limited_nodes
          @limited_nodes ||= begin
            if last
              paginated_items = sliced_items.last(limit_value + 1)
              @previous_item = paginated_items[0] if paginated_items.length > limit_value

              paginated_items.last(limit_value)
            else
              paginated_items = sliced_items.first(limit_value + 1)
              @next_item = paginated_items[limit_value]

              paginated_items.first(limit_value)
            end
          end
        end

        def sliced_items
          if first && last
            raise Gitlab::Graphql::Errors::ArgumentError, "Can only provide either `before` or `after`, not both"
          end

          if last && after.present?
            raise Gitlab::Graphql::Errors::ArgumentError, "Can not retrive last N records with after!"
          end

          if first && before.present?
            raise Gitlab::Graphql::Errors::ArgumentError, "Can not retrive first N records with before!"
          end

          items.search_after(decoded_cursor) if decoded_cursor.present?

          items
        end

        def decoded_cursor
          @decoded_cursor ||= begin
            if before.present?
              ordering_from_encoded_json(before)
            elsif after.present?
              ordering_from_encoded_json(after)
            end
          end
        end

        def ordering_from_encoded_json(cursor)
          Gitlab::Json.parse(decode(cursor))
        rescue JSON::ParserError
          raise Gitlab::Graphql::Errors::ArgumentError, "Please provide a valid cursor"
        end

        def limit_value
          @limit_value ||= [first, last, max_page_size || GitlabSchema.default_max_page_size].compact.min
        end
      end
    end
  end
end
