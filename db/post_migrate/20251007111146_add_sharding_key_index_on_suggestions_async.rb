# frozen_string_literal: true

class AddShardingKeyIndexOnSuggestionsAsync < Gitlab::Database::Migration[2.3]
  INDEX_NAME = 'index_suggestions_on_namespace_id'

  milestone '18.5'

  def up
    # TODO: Index to be created synchronously in https://gitlab.com/gitlab-org/gitlab/-/work_items/575889
    prepare_async_index :suggestions, :namespace_id, name: INDEX_NAME
  end

  def down
    unprepare_async_index :suggestions, :namespace_id, name: INDEX_NAME
  end
end
