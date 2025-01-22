# frozen_string_literal: true

class AddAiCodeSuggestionsForeignKey < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::PartitioningMigrationHelpers::ForeignKeyHelpers
  include Gitlab::Database::PartitioningMigrationHelpers::IndexHelpers

  disable_ddl_transaction!
  milestone '17.9'

  INDEX_NAME = 'index_ai_code_suggestion_events_on_personal_namespace_id'

  def up
    add_concurrent_partitioned_foreign_key :ai_code_suggestion_events, :namespaces, column: :personal_namespace_id,
      on_delete: :cascade

    add_concurrent_partitioned_index :ai_code_suggestion_events, :personal_namespace_id, name: INDEX_NAME
  end

  def down
    with_lock_retries do
      remove_foreign_key :ai_code_suggestion_events, column: :personal_namespace_id
    end

    remove_concurrent_partitioned_index_by_name :ai_code_suggestion_events, INDEX_NAME
  end
end
