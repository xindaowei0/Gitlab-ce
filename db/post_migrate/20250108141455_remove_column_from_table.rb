# frozen_string_literal: true

class RemoveColumnFromTable < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.8'

  def up
    remove_column :application_settings, :elasticsearch_aws
    remove_column :zoekt_indices, :metadata
  end

  def down
    add_column :application_settings, :elasticsearch_aws, :boolean, default: false, null: false
    add_column :zoekt_indices, :metadata, :jsonb, default: {}, null: false
  end
end
