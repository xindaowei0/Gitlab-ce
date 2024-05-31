# frozen_string_literal: true

require_relative '../../qa_helpers'

module RuboCop
  module Cop
    module QA
      # This cop checks for the usages of Runtime::Feature in QA specs and enforces
      # the presence of the `:feature_flag` metadata.
      # @example
      class FeatureFlags < RuboCop::Cop::Cop
        include QAHelpers

        MESSAGE = "Apply the `:feature_flag` metadata to the test to use `%{feature}` in end-to-end tests."
        CONSTS = %w[Runtime::Feature QA::Runtime::Feature].freeze

        def_node_matcher :const_receiver, <<~PATTERN
          (send $const ...)
        PATTERN

        def on_send(node)
          return unless in_end_to_end_test?(node)
          return unless CONSTS.include?(const_receiver(node)&.const_name)
          return if has_required_metadata?(node)

          add_offense(node, message: format(MESSAGE, feature: const_receiver(node).const_name))
        end

        private

        def has_required_metadata?(node)
          node.ancestors.any? { |a| a.each_node.any? { |n| n if n.sym_type? && n.value == :feature_flag } }
        end
      end
    end
  end
end
