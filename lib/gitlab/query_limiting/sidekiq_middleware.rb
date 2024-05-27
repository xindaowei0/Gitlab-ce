# frozen_string_literal: true

module Gitlab
  module QueryLimiting
    # Middleware for reporting (or raising) when a request performs more than a
    # certain amount of database queries.
    class SidekiqMiddleware
      CONTROLLER_KEY = 'action_controller.instance'
      ENDPOINT_KEY = 'api.endpoint'

      def call(worker, job, queue)
        transaction, retval = ::Gitlab::QueryLimiting::Transaction.run do
          yield
        end

        transaction.action = action_name(worker)
        transaction.act_upon_results

        retval
      end

      private

      def action_name(worker)
        worker.class.name
      end
    end
  end
end
