# frozen_string_literal: true

module Projects
  module ImportExport
    class PruneExpiredExportJobsService
      class << self
        def execute
          delete_uploads_for_expired_jobs
          delete_expired_jobs
        end

        private

        def delete_expired_jobs
          loop do
            deleted_count = ProjectExportJob.prunable.limit(1000).delete_all
            break if deleted_count == 0
          end
        end

        def delete_uploads_for_expired_jobs
          prunable_scope = ProjectExportJob.prunable
          iterator = Gitlab::Pagination::Keyset::Iterator.new(scope: prunable_scope.order_by_updated_at)

          iterator.each_batch(of: 1000) do |prunable_job_batch|
            loop do
              prunable_uploads = uploads_for_expired_jobs(prunable_job_batch)
              prunable_upload_keys = prunable_uploads.begin_fast_destroy

              deleted_count = prunable_uploads.delete_all

              break if deleted_count == 0

              Upload.finalize_fast_destroy(prunable_upload_keys)
            end
          end
        end

        def uploads_for_expired_jobs(prunable_jobs)
          prunable_export_uploads = Projects::ImportExport::RelationExportUpload
            .for_project_export_jobs(prunable_jobs.select(:id))

          Upload.for_model_type_and_id(
            Projects::ImportExport::RelationExportUpload,
            prunable_export_uploads.select(:id)
          )
        end
      end
    end
  end
end
