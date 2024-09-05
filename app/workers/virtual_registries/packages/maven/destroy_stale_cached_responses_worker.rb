# frozen_string_literal: true

module VirtualRegistries
  module Packages
    module Maven
      class DestroyStaleCachedResponsesWorker
        include ApplicationWorker
        include ::Packages::CleanupArtifactWorker

        MAX_CAPACITY = 2

        data_consistency :sticky
        urgency :low
        idempotent!

        queue_namespace :dependency_proxy_blob
        feature_category :virtual_registry

        deduplicate :until_executed

        def max_running_jobs
          MAX_CAPACITY
        end

        private

        def model
          ::VirtualRegistries::Packages::Maven::CachedResponse
        end

        def next_item
          model.next_pending_destruction(order_by: nil)
        end

        def log_metadata(cached_response)
          log_extra_metadata_on_done(:cached_response_id, cached_response.id)
        end

        def log_cleanup_item(cached_response)
          logger.info(
            structured_payload(
              cached_response_id: cached_response.id
            )
          )
        end
      end
    end
  end
end
