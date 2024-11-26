# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Identity
      class Passthrough
        include Sidekiq::ClientMiddleware

        def call(_worker_class, job, _queue, _redis_pool)
          ::Gitlab::Auth::Identity.current_identity.try do |identity|
            identity.store_in_job(job)
          end

          yield
        end
      end
    end
  end
end
