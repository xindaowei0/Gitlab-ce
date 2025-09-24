# frozen_string_literal: true

class ValidateJiraConnectInstallationsNotNullConstraintOnOrganizationId < Gitlab::Database::Migration[2.3]
  milestone '18.5'
  disable_ddl_transaction!

  TABLE_NAME = :jira_connect_installations
  COLUMN_NAME = :organization_id
  CONSTRAINT_NAME = :check_dc0d039821

  def up
    validate_not_null_constraint :jira_connect_installations, :organization_id
  end

  def down
    # no-op
  end
end
