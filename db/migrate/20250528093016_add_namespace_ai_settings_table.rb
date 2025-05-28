# frozen_string_literal: true

class AddNamespaceAiSettingsTable < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  disable_ddl_transaction!

  def up
    create_table :namespace_ai_settings, id: false do |t|
      t.references :namespaces, primary_key: true, default: nil, index: { unique: true },
        foreign_key: { on_delete: :cascade }

      t.boolean :duo_workflow_mcp_support, default: false
    end
  end

  def down
    drop_table :namespace_ai_settings
  end
end
