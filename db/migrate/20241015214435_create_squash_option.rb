# frozen_string_literal: true

class CreateSquashOption < Gitlab::Database::Migration[2.2]
  milestone '17.5'

  # TODO: Split this into separate migrations
  def change
    create_table :squash_options do |t|
      t.references :project, foreign_key: true, null: false
      t.references :protected_branch, foreign_key: true, index: false
      t.integer :setting, limit: 2, null: false
    end

    add_index :squash_options, :protected_branch_id, unique: true, name: 'index_squash_options_by_protected_branch_id'
    add_index(
      :squash_options,
      :project_id,
      name: 'index_squash_options_by_project_id',
      unique: true,
      where: 'protected_branch_id IS NULL'
    )
  end
end
