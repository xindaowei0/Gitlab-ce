# frozen_string_literal: true

module RuboCop
  module Cop
    module Gitlab
      class PolicyConditionScope < RuboCop::Cop::Base
        MSG = 'Condition uses both @user and @subject but specifies a scope.'

        def on_block(node)
          return unless node.send_node.method_name == :condition
          return unless has_scope?(node.send_node)

          return unless node.body.source.include?('@user') && node.body.source.include?('@subject')

          # Find the scope arg node to highlight in the offense
          scope_arg = find_scope_arg(node.send_node)
          add_offense(scope_arg) if scope_arg
        end

        private

        def has_scope?(node)
          node.arguments.any? do |arg|
            arg.hash_type? && arg.pairs.any? { |pair| pair.key.value == :scope }
          end
        end

        def find_scope_arg(node)
          node.arguments.each do |arg|
            next unless arg.hash_type?

            arg.pairs.each do |pair|
              return pair if pair.key.value == :scope
            end
          end

          nil
        end
      end
    end
  end
end
