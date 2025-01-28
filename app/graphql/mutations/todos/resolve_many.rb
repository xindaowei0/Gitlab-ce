# frozen_string_literal: true

module Mutations
  module Todos
    class ResolveMany < BaseMany
      graphql_name 'TodoResolveMany'

      private

      def process_todos(todos)
        TodoService.new.resolve_todos(todos, current_user)
      end
    end
  end
end
