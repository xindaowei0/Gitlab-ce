# frozen_string_literal: true

class CreateWorkspacePorts < Gitlab::Database::Migration[2.2]
  milestone '17.7'

  def change
    create_table :workspace_ports do |t|
      t.references :workspace, null: false, foreign_key: { on_delete: :cascade }
      t.integer :port_number, null: false
      t.text :visibility, null: false, default: 'private', limit: 256
      t.timestamps_with_timezone null: false
    end
  end
end
