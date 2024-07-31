# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateComplianceChecks < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  # rubocop:disable Migration/EnsureFactoryForTable -- False Positive
  def change
    create_table :compliance_checks do |t|
      t.timestamps_with_timezone null: false
      t.bigint :requirement_id, null: false
      t.bigint :namespace_id, null: false
      t.integer :check_name, null: false, limit: 2

      t.index :requirement_id
      t.index :namespace_id
      t.index [:requirement_id, :check_name], unique: true, name: 'u_compliance_checks_for_requirement'
    end
  end
  # rubocop:enable Migration/EnsureFactoryForTable -- False Positive
end
