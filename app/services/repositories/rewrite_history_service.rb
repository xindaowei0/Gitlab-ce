# frozen_string_literal: true

# Rewrites repository history via RewriteHistory RPC:
# - deletes requested blobs in a repository
module Repositories
  class RewriteHistoryService < ::BaseService
    def execute(blob_oids:)
      return ServiceResponse.error(message: _('Access Denied')) unless allowed?
      return ServiceResponse.error(message: _('blob_oids are not set')) if blob_oids.blank?

      project.set_repository_read_only!
      client = Gitlab::GitalyClient::CleanupService.new(project.repository)
      client.rewrite_history(blobs: blob_oids)

      audit_removals(blob_oids)

      ServiceResponse.success
    rescue Project::RepositoryReadOnlyError, ArgumentError => e
      ServiceResponse.error(message: e.message)
    ensure
      project.set_repository_writable!
    end

    private

    def allowed?
      Ability.allowed?(current_user, :owner_access, project)
    end

    def audit_removals(blob_oids)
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
