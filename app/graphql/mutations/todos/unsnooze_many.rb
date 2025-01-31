# frozen_string_literal: true

module Mutations
  module Todos
    class UnsnoozeMany < BaseMany
      graphql_name 'TodoUnsnoozeMany'

      private

      def process_todos(todos)
        ::Todos::SnoozingService.new.unsnooze_todos(todos)
        todos.ids # rubocop: disable CodeReuse/ActiveRecord -- need record ids for API response
      end

      def todo_state_to_find
        :pending
      end
    end
  end
end
