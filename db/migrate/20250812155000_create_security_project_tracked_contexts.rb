# frozen_string_literal: true

class CreateSecurityProjectTrackedContexts < Gitlab::Database::Migration[2.3]
  milestone '18.3'

  disable_ddl_transaction!

  def up
    create_table :security_project_tracked_contexts do |t|
      t.bigint :project_id, null: false
      t.text :context_name, null: false
      t.integer :context_type, limit: 2, null: false, default: 1
      t.boolean :is_default, null: false, default: false
      t.boolean :tracked, null: false, default: false
      t.timestamps_with_timezone null: false

      t.index [:project_id, :context_name, :context_type], unique: true,
        name: 'index_security_project_tracked_contexts_on_project_context'
    end

    add_text_limit :security_project_tracked_contexts, :context_name, 256
  end

  def down
    drop_table :security_project_tracked_contexts
  end
end
