# frozen_string_literal: true

module DependencyProxy
  class CleanupDependencyProxyWorker
    include ApplicationWorker
    include CronjobQueue # rubocop:disable Scalability/CronWorkerContext

    data_consistency :always
    idempotent!

    feature_category :virtual_registry

    def perform
      enqueue_blob_cleanup_job if DependencyProxy::Blob.pending_destruction.any?
      enqueue_manifest_cleanup_job if DependencyProxy::Manifest.pending_destruction.any?

      return unless ::VirtualRegistries::Packages::Maven::CachedResponse.pending_destruction.any?

      enqueue_vreg_maven_pkgs_cached_response_job
    end

    private

    def enqueue_blob_cleanup_job
      DependencyProxy::CleanupBlobWorker.perform_with_capacity
    end

    def enqueue_manifest_cleanup_job
      DependencyProxy::CleanupManifestWorker.perform_with_capacity
    end

    def enqueue_vreg_maven_pkgs_cached_response_job
      ::VirtualRegistries::Packages::Maven::DestroyStaleCachedResponsesWorker.perform_with_capacity
    end
  end
end
