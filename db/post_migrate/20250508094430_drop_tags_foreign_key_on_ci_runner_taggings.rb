# frozen_string_literal: true

class DropTagsForeignKeyOnCiRunnerTaggings < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!

  milestone '18.0'

  TAGGINGS_TABLE = :ci_runner_taggings
  FOREIGN_KEY = :fk_rails_6d510634c7

  def up
    remove_foreign_key_if_exists(TAGGINGS_TABLE, name: FOREIGN_KEY)
  end

  def down
    add_concurrent_foreign_key TAGGINGS_TABLE, :tags, name: FOREIGN_KEY, column: :id, on_delete: :cascade
  end
end
