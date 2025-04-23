# frozen_string_literal: true

class CreateImportPlaceholderUserAttributes < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  def change
    create_table :import_placeholder_user_attributes do |t|
      t.references :placeholder_user, index: true,
        foreign_key: { to_table: :users, on_delete: :cascade }
      t.boolean :marked_for_deletion, null: false, default: false
      t.integer :deletion_attempts, null: false, default: 0
      t.datetime_with_timezone :last_deletion_attempt_at
      t.timestamps_with_timezone null: false
    end
  end
end
