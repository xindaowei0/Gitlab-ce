# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Identity
      class Populate
        include Sidekiq::ServerMiddleware

        def call(_worker, job, _queue)
          ::Gitlab::Auth::Identity.restore_from_sidekiq_job(job)

          yield
        end
      end
    end
  end
end
