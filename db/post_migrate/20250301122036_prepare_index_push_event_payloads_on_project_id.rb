# frozen_string_literal: true

class PrepareIndexPushEventPayloadsOnProjectId < Gitlab::Database::Migration[2.2]
  milestone '17.10'
  disable_ddl_transaction!

  INDEX_NAME = 'index_push_event_payloads_on_project_id'

  def up
    prepare_async_index :push_event_payloads, :project_id, name: INDEX_NAME
  end

  def down
    unprepare_async_index :push_event_payloads, INDEX_NAME
  end
end
