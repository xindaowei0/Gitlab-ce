# frozen_string_literal: true

module Todos
  module Destroy
    # Service class for deleting all done todos for user.
    class AllDoneService
      def initialize(user_id)
        @user = UserFinder.new(user_id).find_by_id
      end

      def execute
        todos.delete_all
      end

      private

      attr_reader :user

      def todos
        return Todo.none if user.nil?

        Todo.for_user(user).with_state(:done)
      end
    end
  end
end
