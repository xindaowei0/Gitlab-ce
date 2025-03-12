# frozen_string_literal: true

module Mutations
  module Todos
    class DeleteMany < BaseMany
      graphql_name 'TodoDeleteMany'

      private

      def process_todos(todos)
        ::Todos::Destroy::DoneTodosService.new.execute(todos)
      end

      def todo_state_to_find
        :done
      end
    end
  end
end
