# frozen_string_literal: true

class DropInvalidVulnerabilitiesGdk < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '16.9'

  def up
    Vulnerability.where(finding_id: nil).delete_all if Gitlab.dev_or_test_env?
  end

  def down; end
end
