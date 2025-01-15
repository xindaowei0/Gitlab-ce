# frozen_string_literal: true

class AddDastScannerProfilesBuildsProjectIdFk < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.9'

  def up
    add_concurrent_foreign_key :dast_scanner_profiles_builds, :projects, column: :project_id, on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :dast_scanner_profiles_builds, column: :project_id
    end
  end
end
