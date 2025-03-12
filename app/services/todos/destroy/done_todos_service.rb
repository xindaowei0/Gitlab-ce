# frozen_string_literal: true

module Todos
  module Destroy
    class DoneTodosService < ::Todos::Destroy::BaseService
      extend ::Gitlab::Utils::Override

      def execute(todos)
        todos.delete_all
      end
    end
  end
end
