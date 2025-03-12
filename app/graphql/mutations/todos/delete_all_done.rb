# frozen_string_literal: true

module Mutations
  module Todos
    class DeleteAllDone < ::Mutations::BaseMutation
      graphql_name 'TodoDeleteAllDone'

      field :todos, [::Types::TodoType],
        null: false,
        description: 'Updated to-do items.'

      def resolve
        todos = authorized_find_all_pending_by_current_user
        updated_ids = process_todos(todos)

        {
          updated_ids: updated_ids,
          todos: Todo.id_in(updated_ids),
          errors: errors_on_objects(todos)
        }
      end

      private

      def process_todos(todos)
        ::Todos::Destroy::DoneTodosService.new.execute(todos)
      end

      def authorized_find_all_pending_by_current_user
        return Todo.none if current_user.nil?

        Todo.for_user(current_user).with_state(todo_state_to_find)
      end

      def errors_on_objects(todos)
        todos.flat_map { |todo| errors_on_object(todo) }
      end

      def todo_state_to_find
        :done
      end
    end
  end
end
