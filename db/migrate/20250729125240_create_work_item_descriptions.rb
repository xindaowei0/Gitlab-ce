# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateWorkItemDescriptions < Gitlab::Database::Migration[2.3]
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  skip_require_disable_ddl_transactions!
  milestone '18.4'

  TABLE_NAME = :work_item_descriptions

  def up
    create_table TABLE_NAME, if_not_exists: true, options: 'PARTITION BY HASH (root_namespace_id)',
      primary_key: [:work_item_id, :root_namespace_id] do |t|
      t.bigint :work_item_id, null: false
      t.bigint :namespace_id, null: false
      t.bigint :root_namespace_id, null: false
      t.bigint :last_edited_by_id
      t.integer :lock_version, default: 0
      t.integer :cached_markdown_version
      t.datetime_with_timezone :last_edited_at
      t.tsvector :search_vector
      t.text :description # rubocop:disable Migration/AddLimitToTextColumns -- keeps compatibility with existing table
      t.text :description_html # rubocop:disable Migration/AddLimitToTextColumns -- keeps compatibility with existing table
    end

    create_hash_partitions(TABLE_NAME, 64)

    add_index TABLE_NAME, :description,
      using: :gin,
      opclass: { description: :gin_trgm_ops },
      where: 'description IS NOT NULL',
      name: 'idx_work_item_descriptions_on_description_trigram'

    add_index TABLE_NAME, :search_vector,
      using: :gin,
      name: 'idx_work_item_descriptions_on_search_vector'
  end

  def down
    drop_table TABLE_NAME
  end
end
