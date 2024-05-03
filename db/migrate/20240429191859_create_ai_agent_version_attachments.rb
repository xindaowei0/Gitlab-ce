# frozen_string_literal: true

class CreateAiAgentVersionAttachments < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.0'

  def up
    create_table :ai_agent_version_attachments do |t|
      t.references :ai_agent_version, null: false, foreign_key: { on_delete: :cascade, to_table: :ai_agent_versions },
        index: true
      t.references :ai_vectorizable_file, null: false,
        foreign_key: { on_delete: :cascade, to_table: :ai_vectorizable_files }, index: true
      t.timestamps_with_timezone null: false
    end
  end

  def down
    drop_table :ai_agent_version_attachments
  end
end
