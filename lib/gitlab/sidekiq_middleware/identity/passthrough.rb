# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Identity
      class Passthrough
        include Sidekiq::ClientMiddleware

        def call(_worker_class, job, _queue, _redis_pool)
          identity = ::Gitlab::Auth::Identity.current_identity
          identity.store_in_job(job) if identity&.composite?

          yield
        end
      end
    end
  end
end
