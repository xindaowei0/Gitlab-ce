# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Organizations
      class Client
        def call(worker_class, job, queue, _redis_pool, &block)
          raise "The Sidekiq job already has organization_id defined" if job['organization_id']

          job['organization_id'] ||= ::Current.organization.id
          yield
        end
      end
    end
  end
end
