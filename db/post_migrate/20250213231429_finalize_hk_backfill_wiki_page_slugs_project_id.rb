# frozen_string_literal: true

class FinalizeHkBackfillWikiPageSlugsProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.9'

  disable_ddl_transaction!

  restrict_gitlab_migration gitlab_schema: :gitlab_main_cell

  def up
    # no-op
  end

  def down; end
end
