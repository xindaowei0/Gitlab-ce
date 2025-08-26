# frozen_string_literal: true

class CreateSecretRotationInfos < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  disable_ddl_transaction!

  def change
    create_table :secret_rotation_infos do |t|
      t.references :project, null: false, foreign_key: { on_delete: :cascade }
      t.text :secret_name, null: false, limit: 255
      t.integer :secret_metadata_version, null: false
      t.integer :rotation_interval_days, null: false
      t.datetime_with_timezone :next_reminder_at, null: false
      t.datetime_with_timezone :last_reminder_sent_at

      t.timestamps_with_timezone
    end

    add_index :secret_rotation_infos,
      [:project_id, :secret_name, :secret_metadata_version],
      unique: true,
      name: 'idx_secret_rotation_infos_project_secret'

    add_index :secret_rotation_infos, :next_reminder_at, name: 'idx_secret_rotation_infos_reminder_at'
  end
end
