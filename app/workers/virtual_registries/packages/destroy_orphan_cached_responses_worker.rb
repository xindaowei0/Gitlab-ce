# frozen_string_literal: true

module VirtualRegistries
  module Packages
    class DestroyOrphanCachedResponsesWorker
      include ApplicationWorker
      include LimitedCapacity::Worker

      MAX_CAPACITY = 2

      data_consistency :sticky
      urgency :low
      idempotent!

      queue_namespace :dependency_proxy_blob
      feature_category :virtual_registry

      def perform_work(model); end
    end
  end
end
