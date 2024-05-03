# frozen_string_literal: true

class CreateAiVectorizableFiles < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  milestone '17.0'

  def up
    create_table :ai_vectorizable_files do |t|
      t.text :name, null: false
      t.text :file, null: false
      t.timestamps_with_timezone null: false
    end

    add_text_limit :ai_vectorizable_files, :name, 255
    add_text_limit :ai_vectorizable_files, :file, 255
  end

  def down
    drop_table :ai_vectorizable_files
  end
end
