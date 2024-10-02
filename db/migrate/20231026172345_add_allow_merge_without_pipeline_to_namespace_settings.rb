# frozen_string_literal: true

class AddAllowMergeWithoutPipelineToNamespaceSettings < Gitlab::Database::Migration[2.2]
  milestone '16.6'

  def change
    add_column :namespace_settings, :allow_merge_without_pipeline, :boolean, default: false, null: false
  end
end
