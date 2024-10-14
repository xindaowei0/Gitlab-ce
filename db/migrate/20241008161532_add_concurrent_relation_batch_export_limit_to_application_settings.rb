# frozen_string_literal: true

class AddConcurrentRelationBatchExportLimitToApplicationSettings < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  def change
    add_column :application_settings, :concurrent_relation_batch_export_limit, :smallint, default: 25, null: false
  end
end
