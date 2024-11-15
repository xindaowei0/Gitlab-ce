# frozen_string_literal: true

class MoveAllReadyZoektIndicesToPending < Gitlab::Database::Migration[2.2]
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.6'

  def up
    # Since this was done manually for dotcom, this migration should only
    # be run for self managed customers
    return if ::Gitlab.com?

    Search::Zoekt::Index.ready.each_batch.update_all(state: :pending)
  end

  def down
    # no-op
  end
end
