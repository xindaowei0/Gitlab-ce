# frozen_string_literal: true

class EmptySecurityPolicies < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!
  milestone '17.0'

  class SecurityPolicy < MigrationRecord
    self.table_name = 'security_policies'
  end

  def up
    SecurityPolicy.delete_all
  end

  def down; end
end
