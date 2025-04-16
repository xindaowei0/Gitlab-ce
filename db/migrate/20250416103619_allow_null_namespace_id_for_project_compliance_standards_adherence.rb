# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AllowNullNamespaceIdForProjectComplianceStandardsAdherence < Gitlab::Database::Migration[2.2]
  enable_lock_retries!
  milestone '18.0'

  def change
    change_column_null :project_compliance_standards_adherence, :namespace_id, true
  end
end
