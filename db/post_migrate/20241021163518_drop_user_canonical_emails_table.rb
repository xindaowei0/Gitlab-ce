# frozen_string_literal: true

class DropUserCanonicalEmailsTable < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  disable_ddl_transaction!

  def up
    with_lock_retries do
      remove_foreign_key_if_exists :user_canonical_emails, column: :user_id, reverse_lock_order: true
    end

    drop_table :user_canonical_emails if table_exists?(:user_canonical_emails)
  end

  def down
    with_lock_retries do
      create_table :user_canonical_emails do |t|
        t.timestamps_with_timezone
        t.references :user, index: false, null: false, foreign_key: { on_delete: :cascade }
        t.string :canonical_email, null: false, index: true, limit: 255
      end
    end

    add_index :user_canonical_emails, [:user_id, :canonical_email], unique: true
    add_index :user_canonical_emails, :user_id, unique: true
  end
end
