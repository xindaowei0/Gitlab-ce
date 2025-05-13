# frozen_string_literal: true

module RuboCop
  module Cop
    module Database
      class AvoidScopeTo < RuboCop::Cop::Base
        include RangeHelp

        MSG = "Avoid using `scope_to` inside batched background migration class definitions https://docs.gitlab.com/development/database/batched_background_migrations/#use-of-scope_to"

        def on_class(node)
          node.each_descendant(:send) do |send_node|
            next unless send_node.method?(:scope_to)

            add_offense(send_node.loc.selector)
          end
        end
      end
    end
  end
end
