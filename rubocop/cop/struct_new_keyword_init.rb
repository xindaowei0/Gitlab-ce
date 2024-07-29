# frozen_string_literal: true

module RuboCop
  module Cop
    class StructNewKeywordInit < RuboCop::Cop::Base
      MSG = 'Set `keyword_init: true` here for best compatibility. ' \
        'Starting in Ruby 3.2, #new will accept keyword arguments ' \
        'because `keyword_init` will be true by default.'

      def_node_matcher :has_struct_new?, <<~PATTERN
        (send (const {nil?} :Struct) :new ...)
      PATTERN

      def_node_matcher :keyword_init_true?, <<~PATTERN
        (send (const {nil?} :Struct) :new ... (hash ... (pair (sym {:keyword_init}) {true}) ...))
      PATTERN

      def on_send(node)
        return unless has_struct_new?(node)
        return if keyword_init_true?(node)

        add_offense(node)
      end
    end
  end
end
