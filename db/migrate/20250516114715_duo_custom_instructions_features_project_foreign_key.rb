# frozen_string_literal: true

class DuoCustomInstructionsFeaturesProjectForeignKey < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  INDEX_NAME = 'index_duo_custom_instruction_features_project_id'

  def up
    add_concurrent_foreign_key :duo_custom_instruction_features, :projects, column: :project_id, on_delete: :cascade
    add_concurrent_index :duo_custom_instruction_features, :project_id, name: INDEX_NAME
  end

  def down
    with_lock_retries do
      remove_foreign_key :duo_custom_instruction_features, column: :project_id
    end

    remove_concurrent_index_by_name :duo_custom_instruction_features, INDEX_NAME
  end
end
