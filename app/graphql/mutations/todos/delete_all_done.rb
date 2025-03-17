# frozen_string_literal: true

module Mutations
  module Todos
    class DeleteAllDone < ::Mutations::BaseMutation
      graphql_name 'TodoDeleteAllDone'

      def resolve
        Todos::DeleteAllDoneWorker.perform_async(current_user.id) # rubocop:disable CodeReuse/Worker -- we need to do this asynchronously

        {
          message: format(_('Your request has succeeded. Results will be visible in a couple of minutes.')),
          errors: []
        }
      end
    end
  end
end
