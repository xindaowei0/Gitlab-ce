# frozen_string_literal: true

class CreateDuoCustomInstructionFeaturesTable < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.1'

  INDEX_NAME = 'index_duo_custom_instruction_feature_on_instruction_and_feature'
  FK_INDEX_NAME = 'idx_duo_custom_instr_features_on_instr_id'

  def up
    create_table :duo_custom_instruction_features do |t| # rubocop:disable Migration/EnsureFactoryForTable -- Factory exists `duo_custom_instruction_feature`
      t.references :duo_custom_instruction, null: false,
        foreign_key: { on_delete: :cascade },
        index: { name: FK_INDEX_NAME }

      t.integer :feature, null: false
      t.boolean :enabled, null: false, default: false

      t.timestamps_with_timezone null: false
    end

    add_concurrent_index :duo_custom_instruction_features,
      [:duo_custom_instruction_id, :feature],
      unique: true,
      name: INDEX_NAME
  end

  def down
    if index_exists_by_name?(:duo_custom_instruction_features, INDEX_NAME)
      remove_concurrent_index_by_name :duo_custom_instruction_features, INDEX_NAME
    end

    drop_table :duo_custom_instruction_features
  end
end
