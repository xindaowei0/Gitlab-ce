# frozen_string_literal: true

class PrepareIndexForOrgIdOnSnippets < Gitlab::Database::Migration[2.2]
  milestone '17.1'

  TABLE_NAME = :snippets
  INDEX_NAME = 'index_snippets_on_organization_id'

  # TODO: Index to be created synchronously in https://gitlab.com/gitlab-org/gitlab/-/issues/466096
  def up
    prepare_async_index TABLE_NAME, :organization_id, name: INDEX_NAME
  end

  def down
    unprepare_async_index TABLE_NAME, :organization_id, name: INDEX_NAME
  end
end
