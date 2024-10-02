# frozen_string_literal: true

module Ci
  module JobToken
    class Permission < Ci::ApplicationRecord
      self.table_name = 'ci_job_token_permissions'

      belongs_to :source_project, class_name: 'Project'

      has_many :project_scope_links, foreign_key: :job_token_permission_id,
        class_name: 'Ci::JobToken::ProjectScopeLink', inverse_of: :job_token_permission

      has_many :group_scope_links, foreign_key: :job_token_permission_id,
        class_name: 'Ci::JobToken::GroupScopeLink', inverse_of: :job_token_permission

      validates :policies, json_schema: { filename: 'ci_job_token_policies' }
    end
  end
end
