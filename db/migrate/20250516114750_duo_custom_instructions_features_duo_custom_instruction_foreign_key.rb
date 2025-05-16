# frozen_string_literal: true

class DuoCustomInstructionsFeaturesDuoCustomInstructionForeignKey < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  milestone '18.1'

  def up
    add_concurrent_foreign_key :duo_custom_instruction_features, :duo_custom_instructions,
      column: :duo_custom_instruction_id,
      on_delete: :cascade
  end

  def down
    with_lock_retries do
      remove_foreign_key :duo_custom_instruction_features, column: :duo_custom_instruction_id
    end
  end
end
