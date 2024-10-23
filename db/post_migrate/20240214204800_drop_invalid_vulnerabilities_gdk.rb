# frozen_string_literal: true

class DropInvalidVulnerabilitiesGdk < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '16.10'

  # migration schema changed to `gitlab_sec` from `gitlab_main`, both need to be finalized.
  restrict_gitlab_migration gitlab_schema: :gitlab_sec

  class Vulnerability < MigrationRecord
    self.table_name = 'vulnerabilities'
  end

  def up
    Vulnerability.where(finding_id: nil).delete_all if Gitlab.dev_or_test_env?
  end

  def down; end
end
