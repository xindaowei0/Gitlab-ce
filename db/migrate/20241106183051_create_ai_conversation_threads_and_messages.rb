# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateAiConversationThreadsAndMessages < Gitlab::Database::Migration[2.2]
  # When using the methods "add_concurrent_index" or "remove_concurrent_index"
  # you must disable the use of transactions
  # as these methods can not run in an existing transaction.
  # When using "add_concurrent_index" or "remove_concurrent_index" methods make sure
  # that either of them is the _only_ method called in the migration,
  # any other changes should go in a separate migration.
  # This ensures that upon failure _only_ the index creation or removing fails
  # and can be retried or reverted easily.
  #
  # To disable transactions uncomment the following line and remove these
  # comments:
  # disable_ddl_transaction!
  milestone '17.6'

  # Add dependent 'batched_background_migrations.queued_migration_version' values.
  # DEPENDENT_BATCHED_BACKGROUND_MIGRATIONS = []

  def change
    create_table :ai_conversation_threads do |t| # rubocop:disable Migration/EnsureFactoryForTable -- https://gitlab.com/gitlab-org/gitlab/-/issues/468630
      t.references :user, index: true, foreign_key: { on_delete: :cascade }, null: false
      t.integer :conversation_type, limit: 2, null: false
      t.datetime_with_timezone :last_updated_at, null: false
      t.timestamps_with_timezone null: false

      t.index :created_at
    end

    create_table :ai_conversation_messages do |t| # rubocop:disable Migration/EnsureFactoryForTable -- https://gitlab.com/gitlab-org/gitlab/-/issues/468630
      t.references :thread, index: true, foreign_key: { to_table: :ai_conversation_threads, on_delete: :cascade },
        null: false
      t.jsonb :extras, default: {}, null: false
      t.jsonb :error_details, default: {}, null: false
      t.integer :role, limit: 2, null: false
      t.text :content, null: false, limit: 512.kilobytes
      t.text :request_id, limit: 255
      t.text :message_xid, limit: 255
      t.text :referer_url, limit: 255
      t.text :timestamp, limit: 255 # rubocop:disable Migration/Datetime -- This field is unnecessary but required to keep the compatiblity with the Redis storage.
      t.boolean :has_feedback, default: false
      t.bigint :agent_version_id
      t.timestamps_with_timezone null: false

      t.index :created_at
      t.index :message_xid
    end
  end
end
