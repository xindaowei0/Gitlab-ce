# frozen_string_literal: true

class CreateCascadingSettingOverrides < Gitlab::Database::Migration[2.2]
  milestone '16.11'

  def change
    create_table :cascading_setting_overrides do |t|
      t.bigint :namespace_id, null: true
      t.bigint :project_id, null: false
      t.text :key, limit: 255, null: false
      t.boolean :value, null: false

      t.timestamps_with_timezone null: false

      t.index :namespace_id
      t.index :project_id

      t.index [:key, :namespace_id, :project_id], unique: true,
        name: 'unique_cascading_setting_overrides_on_key_namespace_project'
    end
  end
end
