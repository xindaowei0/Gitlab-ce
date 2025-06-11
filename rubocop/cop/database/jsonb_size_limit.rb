# frozen_string_literal: true

module RuboCop
  module Cop
    module Database
      # Enforces size limits on new JSONB column validations
      #
      # This cop ensures that new json_schema validations include explicit
      # size limits to prevent unbounded JSONB growth that can impact database
      # performance at scale.
      #
      # @example
      #   # bad - no size limit specified
      #   validates :metadata, json_schema: { filename: "project_metadata" }
      #
      #   # good - explicit size limit
      #   validates :metadata, json_schema: { filename: "project_metadata", size_limit: 64.kilobytes }
      #
      class JsonbSizeLimit < RuboCop::Cop::Base
        MSG = 'Add explicit `size_limit` to json_schema validation to prevent unbounded JSONB growth. ' \
          'Consider using the default 64KB limit: `size_limit: 64.kilobytes`'

        RESTRICT_ON_SEND = [:validates].freeze

        # @!method json_schema_validation?(node)
        def_node_matcher :json_schema_validation?, <<~PATTERN
          (send nil? :validates
            (sym _)
            (hash
              <(pair (sym :json_schema) (hash $...)) ...>
            )
          )
        PATTERN

        # @!method has_size_limit?(node)
        def_node_matcher :has_size_limit?, <<~PATTERN
          (pair (sym :size_limit) _)
        PATTERN

        def on_send(node)
          json_schema_validation?(node) do |json_schema_pairs|
            next if json_schema_pairs.any? { |pair| has_size_limit?(pair) }

            add_offense(node.loc.selector)
          end
        end
        alias_method :on_csend, :on_send
      end
    end
  end
end
