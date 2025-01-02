# frozen_string_literal: true

require 'rubocop-rspec'

module Rubocop
  module Cop
    module RSpec
      # Checks for `stub_feature_flags` with `before_all`
      #
      # @example
      #
      #   # bad
      #   before_all do
      #     stub_feature_flags(feature_flag: false)
      #   end
      #
      #   # good
      #   before do
      #     stub_feature_flags(feature_flag: false)
      #   end
      class BeforeAllStubFeatureFlags < RuboCop::Cop::RSpec::Base
        MSG = "Use `before` when used with `stub_feature_flags`."

        def_node_matcher :before_all_block?, <<~PATTERN
          (send nil? :before_all ...)
        PATTERN

        def_node_matcher :stub_feature_flags?, <<~PATTERN
          (send nil? :stub_feature_flags ...)
        PATTERN

        RESTRICT_ON_SEND = %i[before_all].freeze

        def on_send(node)
          return unless before_all_block?(node)

          each_send_descendant_in_parent(node) do |descendant|
            add_offense(node, message: MSG) if stub_feature_flags?(descendant)
          end
        end

        private

        def each_send_descendant_in_parent(node, &block)
          node.parent.each_descendant(:send, &block)
        end
      end
    end
  end
end
