# frozen_string_literal: true

class CreateSecurityScanProfilesProjects < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  PROFILE_PROJECT_UNIQUE_INDEX = 'index_security_scan_profiles_projects_on_unique_profile_project'
  PROJECT_INDEX = 'index_security_scan_profiles_projects_on_project_id'

  def change
    create_table :security_scan_profiles_projects do |t|
      t.timestamps_with_timezone null: false
      t.bigint :project_id, null: false
      t.references :security_scan_profile, foreign_key: { on_delete: :cascade }, index: false, null: false

      t.index [:security_scan_profile_id, :project_id], unique: true, name: PROFILE_PROJECT_UNIQUE_INDEX
      t.index :project_id, name: PROJECT_INDEX
    end
  end
end
