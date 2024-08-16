# frozen_string_literal: true

module Gitlab
  module Checks
    class GlobalFilesizeCheckBackground
      include ApplicationWorker

      idempotent!
      deduplicate :none
      data_consistency :always

      sidekiq_options retry: 3
      include Gitlab::Experiment::Dsl

      feature_category :source_code_management
      urgency :high
      worker_resource_boundary :cpu
      weight 5
      loggable_arguments 0, 1, 2, 3

      def perform(project_id, changes)
        @project = Project.find(project_id)
        @changes = changes

        validate
      end

      def validate
        logger.info('running async global filesize check')
        oversized_blobs = Gitlab::Checks::FileSizeCheck::HookEnvironmentAwareAnyOversizedBlobs.new(
          project: @project,
          changes: @changes,
          file_size_limit_megabytes: file_size_limit
        ).find(timeout: 5.minutes)

        return unless oversized_blobs.present?

        logger.warn('stop pushes to branch')
      end

      private

      def file_size_limit
        @project.actual_limits.file_size_limit_mb
      end

      def enforce_global_file_size_limit?
        Feature.enabled?(:enforce_global_file_size_limit, @project)
      end
    end
  end
end
