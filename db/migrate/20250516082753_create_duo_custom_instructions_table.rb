# frozen_string_literal: true

class CreateDuoCustomInstructionsTable < Gitlab::Database::Migration[2.3]
  milestone '18.1'

  def change
    create_table :duo_custom_instructions do |t| # rubocop:disable Migration/EnsureFactoryForTable -- Factory exists `duo_custom_instruction`
      t.references :project, null: false,
        foreign_key: { on_delete: :cascade }

      t.text :name, null: false, limit: 200
      t.text :target_paths, limit: 255
      t.text :instruction, limit: 600

      t.timestamps_with_timezone
    end
  end
end
