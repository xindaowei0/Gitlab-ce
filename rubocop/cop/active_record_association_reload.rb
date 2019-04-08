# frozen_string_literal: true

module RuboCop
  module Cop
    # Cop that blacklists the use of `reload`.
    class ActiveRecordAssociationReload < RuboCop::Cop::Cop
      MSG = 'Use `reset` instead of `reload`. ' \
        'As `reload` will load the rows into memory'

      def_node_matcher :reload?, <<~PATTERN
        (send {send ivar lvar const} :reload ...)
      PATTERN

      def on_send(node)
        return unless reload?(node)

        add_offense(node, location: :expression)
      end
    end
  end
end
