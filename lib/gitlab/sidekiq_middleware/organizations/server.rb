# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Organizations
      class Server
        def call(worker, job, queue, &block)
          if job['organization_id']
            # TODO: Passthrough organization from other sidekiq/web
            ::Current.organization = Gitlab::Current::Organization.from_id(
              job['organization_id']).organization
          end

          yield
        end
      end
    end
  end
end
