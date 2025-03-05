# frozen_string_literal: true

class TestMigrationCi < Gitlab::Database::Migration[2.2]
  milestone '17.10'

  disable_ddl_transaction!

  INDEX_NAME = 'test_index_topics_on_name'

  def up
    add_concurrent_index :topics, :name, name: INDEX_NAME
  end

  def down
    remove_concurrent_index_by_name :topics, INDEX_NAME
  end
end
