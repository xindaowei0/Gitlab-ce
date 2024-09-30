# frozen_string_literal: true

module RuboCop
  module Cop
    module BackgroundMigration
      # Cop that enforces consistent `:gitlab_schema` values being passed to `have_scheduled_batched_migration`
      # in specs.
      #
      # See https://gitlab.com/gitlab-org/gitlab/-/issues/494933
      class ConsistentGitlabSchema < RuboCop::Cop::Base
        MSG = 'Ensure consistent `:gitlab_schema` argument values in `have_scheduled_batched_migration` calls.'

        def_node_search :is_describe_context?, <<~PATTERN
          (begin
            ...
            (send _ :require_migration!)
            (block
              (send
                (const _ :RSpec) :describe
                ...)
              ...
            )
          )
        PATTERN

        def_node_search :have_scheduled_batched_migration_call?, <<~PATTERN
          (send _ :have_scheduled_batched_migration ...)
        PATTERN

        def on_begin(node)
          return unless is_describe_context?(node)

          # Collect all gitlab_schema values from all calls in the describe context
          gitlab_schema_values = []
          first_node = nil
          node.each_descendant(:send) do |child_node|
            next unless have_scheduled_batched_migration_call?(child_node)
            next unless child_node.method_name == :have_scheduled_batched_migration

            hash_args = child_node.arguments&.first
            schema = hash_args&.pairs&.find { |pair| pair.type == :pair && pair.key.children.first == :gitlab_schema }
            schema = schema.value.value if schema
            schema ||= :gitlab_main
            first_node ||= child_node

            gitlab_schema_values << schema
          end

          add_offense(first_node, message: MSG) if gitlab_schema_values.flatten.uniq.size > 1
        end
      end
    end
  end
end
