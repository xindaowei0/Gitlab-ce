# frozen_string_literal: true

class AddTrigramIndexOnSavedViewsFields < Gitlab::Database::Migration[2.3]
  milestone '18.9'
  disable_ddl_transaction!

  def up
    add_concurrent_index :saved_views, :name, name: 'index_saved_views_on_name_trigram', using: :gin,
      opclass: :gin_trgm_ops

    add_concurrent_index :saved_views, :description, name: 'index_saved_views_on_description_trigram', using: :gin,
      opclass: :gin_trgm_ops
  end

  def down
    remove_concurrent_index_by_name :saved_views, 'index_saved_views_on_name_trigram'
    remove_concurrent_index_by_name :saved_views, 'index_saved_views_on_description_trigram'
  end
end
