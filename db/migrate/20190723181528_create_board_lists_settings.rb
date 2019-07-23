class CreateBoardListsSettings < ActiveRecord::Migration[5.2]
  def change
    create_table :board_lists_settings do |t|
      t.boolean :collapsed
      t.references :user, foreign_key: true
      t.references :list, foreign_key: true
      # TODO - A composite index is probably needed
      t.timestamps
    end
  end
end
