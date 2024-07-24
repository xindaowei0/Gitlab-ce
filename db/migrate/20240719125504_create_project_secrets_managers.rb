# frozen_string_literal: true

class CreateProjectSecretsManagers < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  def change
    create_table :project_secrets_managers do |t|
      t.timestamps_with_timezone null: false
      t.references :project, index: true, foreign_key: { on_delete: :cascade }, null: false
      t.integer :status, default: 0, null: false, limit: 2
      t.text :ci_secrets_mount_path, null: false, limit: 255
    end
  end
end
