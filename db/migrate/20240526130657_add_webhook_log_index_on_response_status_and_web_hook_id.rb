# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddWebhookLogIndexOnResponseStatusAndWebHookId < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers

  disable_ddl_transaction!
  milestone '17.1'

  TABLE_NAME = :web_hook_logs
  COLUMN_NAMES = [:web_hook_id, :response_status]
  INDEX_NAME = 'web_hook_logs_on_web_hook_id_and_response_status'

  def up
    add_concurrent_partitioned_index(TABLE_NAME, COLUMN_NAMES, name: INDEX_NAME)
  end

  def down
    remove_concurrent_partitioned_index_by_name(TABLE_NAME, INDEX_NAME)
  end
end
