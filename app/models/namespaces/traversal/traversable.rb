# frozen_string_literal: true

module Namespaces
  module Traversal
    module Traversable
      extend ActiveSupport::Concern

      included do
        scope :within, ->(traversal_ids) do
          traversal_ids_literal = Arel.sql("ARRAY#{traversal_ids}::bigint[]")

          traversal_ids_gteq(traversal_ids)
            .where(Arel::Nodes::NamedFunction.new('next_traversal_ids_sibling', [traversal_ids_literal])
            .gt(arel_table[:traversal_ids]))
        end

        scope :traversal_ids_gteq, ->(traversal_ids) { where(arel_table[:traversal_ids].gteq(traversal_ids)) }
      end
    end
  end
end
