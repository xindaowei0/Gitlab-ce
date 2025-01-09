# frozen_string_literal: true

class RemoveMoreColumnsTest < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.8'

  def up
    remove_column :application_settings, :elasticsearch_search
    remove_column :zoekt_nodes, :metadata
  end

  def down
    add_column :application_settings, :elasticsearch_search, :boolean, default: false, null: false
    add_column :zoekt_nodes, :metadata, :jsonb, default: {}, null: false
  end
end
