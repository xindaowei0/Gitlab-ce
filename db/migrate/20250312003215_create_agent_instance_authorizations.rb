# frozen_string_literal: true

class CreateAgentInstanceAuthorizations < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  def change
    create_table :agent_instance_authorizations do |t|
      t.bigint :project_id, null: false, index: true
      t.bigint :agent_id, null: false, index: { unique: true }, foreign_key: { on_delete: :cascade }
      t.jsonb :config, null: false
    end
  end
end
