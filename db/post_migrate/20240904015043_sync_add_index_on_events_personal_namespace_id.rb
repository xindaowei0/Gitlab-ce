# frozen_string_literal: true

class SyncAddIndexOnEventsPersonalNamespaceId < Gitlab::Database::Migration[2.2]
  milestone '17.4'

  disable_ddl_transaction!

  INDEX = 'index_events_on_personal_namespace_id'

  # rubocop:disable Migration/PreventIndexCreation -- https://gitlab.com/gitlab-org/gitlab/-/issues/462801#note_2081632603
  def up
    add_concurrent_index :events,
      :personal_namespace_id,
      where: 'personal_namespace_id IS NOT NULL',
      name: INDEX
  end
  # rubocop:enable Migration/PreventIndexCreation

  def down
    remove_concurrent_index_by_name :events, INDEX
  end
end
