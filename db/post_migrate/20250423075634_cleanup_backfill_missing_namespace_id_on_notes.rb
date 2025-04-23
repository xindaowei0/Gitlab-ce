# frozen_string_literal: true

class CleanupBackfillMissingNamespaceIdOnNotes < Gitlab::Database::Migration[2.2]
  milestone '18.0'

  MIGRATION = 'BackfillMissingNamespaceIdOnNotes'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  def up
    delete_batched_background_migration(MIGRATION, :notes, :id, [])
  end

  def down; end
end
