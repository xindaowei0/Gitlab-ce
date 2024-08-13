# frozen_string_literal: true

# In this model we log all authorizations from CI_JOB_TOKEN where the scope is disabled.
# We log the source project (where the token comes from) and the target project being
# accessed.
# The purpose of this model is to assist project owners in enabling the job token scope
# and making informed decisions on what to add to the allowlist.

module Ci
  module JobToken
    class Authorization < Ci::ApplicationRecord
      self.table_name = 'ci_job_token_authorizations'

      belongs_to :source_project, class_name: 'Project' # the origin of the token
      belongs_to :target_project, class_name: 'Project' # the project being accessed

      def self.log(source_project:, target_project:)
        # Skip self-referential accesses as they are always allowed and don't need
        # to be logged neither added to the allowlist.
        return if source_project == target_project

        # TODO: do a create or update timestamp or ignore otherwise. Be minimally intrusive
        # create(source_project: source_project, target_project: target_project)

        upsert(
          { source_project_id: source_project.id, target_project_id: target_project.id, authorized_at: Time.current },
          unique_by: [:source_project_id, :target_project_id],
          on_duplicate: :update)
      rescue ActiveRecord::RecordNotUnique
        # Do nothing if the same entry already exists.
      end
    end
  end
end
