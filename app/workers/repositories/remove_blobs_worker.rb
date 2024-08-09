# frozen_string_literal: true

module Repositories
  class RemoveBlobsWorker
    include ApplicationWorker

    idempotent!
    deduplicate :until_executed
    data_consistency :sticky

    feature_category :source_code_management

    def perform(project_id, params = {})
      project = Project.find_by_id(project_id)
      return unless project

      blob_oids = params[:blob_oids]
      return if blob_oids.blank?

      begin
        project.set_repository_read_only!

        client = Gitlab::GitalyClient::CleanupService.new(project.repository)
        client.rewrite_history(blobs: blob_oids)

        audit_removals(project, blob_oids)
      ensure
        project.set_repository_writable!
      end
    end

    private

    def audit_removals(project, blob_oids)
      context = {
        name: 'project_blobs_removal',
        author: current_user,
        scope: project,
        target: project,
        message: 'Project blobs removed',
        additional_details: { blob_oids: blob_oids }
      }

      ::Gitlab::Audit::Auditor.audit(context)
    end
  end
end
