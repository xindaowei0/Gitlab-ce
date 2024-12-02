# frozen_string_literal: true

require_relative '../../code_reuse_helpers'

module RuboCop
  module Cop
    module API
      class ClassLevelAllowAccessWithScope < RuboCop::Cop::Base
        include CodeReuseHelpers

        # This cop checks that allow_access_with_scope is called only at the class level.
        # This is because `allow_access_with_scope` aggregates scopes for each call in a class.
        # Calling `allow_access_with_scope` within a `namespace` or an alias method such as
        # `resource`, `resources`, `segment` or `group` may mislead developers to think the scope
        # would be only allowed within given namespace which is not the case.
        #
        # @example
        #
        # # bad
        # class MyClass < ::API::Base
        #   include APIGuard
        #   namespace 'my_namespace' do
        #     resource :my_resource do
        #       allow_access_with_scope :ai_workflows
        #
        # # good
        # class MyClass < ::API::Base
        #   include APIGuard
        #   allow_access_with_scope :ai_workflows
        #
        MSG = 'allow_access_with_scope should not be called within a namespace'

        def_node_search :find_allow_access_with_scope, <<~PATTERN
          (send nil? :allow_access_with_scope ...)
        PATTERN

        def on_block(node)
          return unless namespace?(node)

          find_allow_access_with_scope(node) do |allow_access_node|
            add_offense(allow_access_node)
          end
        end

        private

        def namespace?(node)
          # In Grape::DSL::Routing::ClassMethods
          # group, segment, resource, and resources are all aliased to namespace
          %w[group namespace resource resources segment].map(&:to_sym).include?(node.method_name)
        end
      end
    end
  end
end
