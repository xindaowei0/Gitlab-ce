# frozen_string_literal: true

class QueueNullifyOrganizationIdForSnippets < Gitlab::Database::Migration[2.2]
  milestone '17.3'

  restrict_gitlab_migration gitlab_schema: :gitlab_main

  MIGRATION = "NullifyOrganizationIdForSnippets"
  DELAY_INTERVAL = 2.minutes
  BATCH_SIZE = 1000
  SUB_BATCH_SIZE = 50

  def up
    # no-op as it is rescheduled via db/post_migrate/20240806150000_requeue_nullify_organization_id_for_snippets.rb
  end

  def down
    # no-op as it is rescheduled via db/post_migrate/20240806150000_requeue_nullify_organization_id_for_snippets.rb
  end
end
