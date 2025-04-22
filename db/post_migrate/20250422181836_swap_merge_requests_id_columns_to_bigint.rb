# frozen_string_literal: true

class SwapMergeRequestsIdColumnsToBigint < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::MigrationHelpers::Swapping
  include Gitlab::Database::MigrationHelpers::ConvertToBigint

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.0'

  TABLE_NAME = 'merge_requests'

  COLUMNS = [
    { name: :latest_merge_request_diff_id_convert_to_bigint, old_name: :latest_merge_request_diff_id },
    { name: :assignee_id_convert_to_bigint, old_name: :assignee_id },
    { name: :author_id_convert_to_bigint, old_name: :author_id },
    { name: :id_convert_to_bigint, old_name: :id },
    { name: :last_edited_by_id_convert_to_bigint, old_name: :last_edited_by_id },
    { name: :merge_user_id_convert_to_bigint, old_name: :merge_user_id },
    { name: :milestone_id_convert_to_bigint, old_name: :milestone_id },
    { name: :source_project_id_convert_to_bigint, old_name: :source_project_id },
    { name: :target_project_id_convert_to_bigint, old_name: :target_project_id },
    { name: :updated_by_id_convert_to_bigint, old_name: :updated_by_id }
  ]

  PRIMARY_KEY = {
    name: :merge_requests_pkey,
    new_index: {
      name: :index_merge_requests_on_id_convert_to_bigint,
      columns: [:id_convert_to_bigint],
      options: { unique: true }
    }
  }

  # Define foreign keys that reference merge_requests or are referenced by merge_requests
  FOREIGN_KEYS = [
    {
      source_table: :merge_request_diffs,
      name: :fk_merge_request_diffs_merge_request_id,
      column: [:merge_request_id],
      target_table: :merge_requests,
      target_column: :id_convert_to_bigint,
      on_delete: :cascade
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_latest_merge_request_diff_id,
      column: [:latest_merge_request_diff_id_convert_to_bigint],
      target_table: :merge_request_diffs,
      target_column: :id_convert_to_bigint,
      on_delete: :set_null
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_author_id,
      column: [:author_id_convert_to_bigint],
      target_table: :users,
      target_column: :id,
      on_delete: :cascade
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_assignee_id,
      column: [:assignee_id_convert_to_bigint],
      target_table: :users,
      target_column: :id,
      on_delete: :nullify
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_merge_user_id,
      column: [:merge_user_id_convert_to_bigint],
      target_table: :users,
      target_column: :id,
      on_delete: :nullify
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_updated_by_id,
      column: [:updated_by_id_convert_to_bigint],
      target_table: :users,
      target_column: :id,
      on_delete: :nullify
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_last_edited_by_id,
      column: [:last_edited_by_id_convert_to_bigint],
      target_table: :users,
      target_column: :id,
      on_delete: :nullify
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_milestone_id,
      column: [:milestone_id_convert_to_bigint],
      target_table: :milestones,
      target_column: :id,
      on_delete: :nullify
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_source_project_id,
      column: [:source_project_id_convert_to_bigint],
      target_table: :projects,
      target_column: :id,
      on_delete: :cascade
    },
    {
      source_table: :merge_requests,
      name: :fk_merge_requests_target_project_id,
      column: [:target_project_id_convert_to_bigint],
      target_table: :projects,
      target_column: :id,
      on_delete: :cascade
    }
  ]

  def up
    # Check if any of the conversion columns exist
    conversion_needed = COLUMNS.any? do |column|
      column_exists?(TABLE_NAME, column[:name].to_s)
    end

    unless conversion_needed
      say "No conversion columns found - skipping swap (columns already using bigint)"
      return
    end

    COLUMNS.each do |column|
      # Ensure background migration is finished for this column
      ensure_backfill_conversion_of_integer_to_bigint_is_finished(
        TABLE_NAME,
        column[:old_name].to_s,
        primary_key: :id
      )

      # Add bigint column index for this column
      add_bigint_column_indexes(TABLE_NAME, column[:old_name].to_s)
    end

    # Add bigint column indexes
    add_bigint_column_indexes(TABLE_NAME, COLUMNS.pluck(:old_name))

    # Create the primary key index if it doesn't exist
    unless index_exists?(TABLE_NAME, :id_convert_to_bigint, name: PRIMARY_KEY[:new_index][:name])
      add_concurrent_index TABLE_NAME, PRIMARY_KEY[:new_index][:columns],
        name: PRIMARY_KEY[:new_index][:name],
        **PRIMARY_KEY[:new_index].fetch(:options, {})
    end

    # Add foreign keys for the bigint columns with temporary names
    create_bigint_foreign_keys

    # Now perform the column swap in a transaction with exclusive locks
    # rubocop:disable Migration/WithLockRetriesDisallowedMethod -- custom implementation
    with_lock_retries(raise_on_exhaustion: true) do
      swap
    end
    # rubocop:enable Migration/WithLockRetriesDisallowedMethod
  end

  def down
    # Check if any of the conversion columns exist
    conversion_needed = COLUMNS.any? do |column|
      column_exists?(TABLE_NAME, column[:name].to_s)
    end

    unless conversion_needed
      say "No conversion columns found - skipping downgrade (columns already using bigint)"
      return
    end

    # For down, we simply swap again
    # First we need to recreate the bigint indexes and foreign keys
    COLUMNS.each do |column|
      add_bigint_column_indexes(TABLE_NAME, column[:old_name].to_s)
    end

    # Create the primary key index if it doesn't exist
    unless index_exists?(TABLE_NAME, :id_convert_to_bigint, name: PRIMARY_KEY[:new_index][:name])
      add_concurrent_index TABLE_NAME, PRIMARY_KEY[:new_index][:columns],
        name: PRIMARY_KEY[:new_index][:name],
        **PRIMARY_KEY[:new_index].fetch(:options, {})
    end

    # Recreate the foreign keys for the bigint columns
    create_bigint_foreign_keys

    # Perform the swap back in a transaction
    # rubocop:disable Migration/WithLockRetriesDisallowedMethod -- custom implementation
    with_lock_retries(raise_on_exhaustion: true) do
      swap
    end
    # rubocop:enable Migration/WithLockRetriesDisallowedMethod
  end

  private

  def create_bigint_foreign_keys
    FOREIGN_KEYS.each do |fk_metadata|
      # Skip if the foreign key already exists
      next if foreign_key_exists?(
        fk_metadata[:source_table],
        fk_metadata[:target_table],
        name: tmp_name(fk_metadata)
      )

      add_concurrent_foreign_key(
        fk_metadata[:source_table],
        fk_metadata[:target_table],
        column: fk_metadata[:column].first,
        target_column: fk_metadata[:target_column],
        name: tmp_name(fk_metadata),
        on_delete: fk_metadata[:on_delete]
      )
    end
  end

  def swap
    # Lock tables in parent-to-child order to reduce chance of deadlocks
    # Projects -> Users -> Milestones -> Merge Requests -> Merge Request Diffs
    tables_to_lock = ["projects", "users", "milestones", TABLE_NAME, "merge_request_diffs"]
    execute "LOCK TABLE #{tables_to_lock.join(', ')} IN ACCESS EXCLUSIVE MODE"

    # Swap each column
    COLUMNS.each do |column|
      temp_name = quote_column_name("#{column[:old_name]}_tmp")
      column_name = quote_column_name(column[:old_name])
      convert_name = quote_column_name(column[:name])

      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{column_name} TO #{temp_name}"
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{convert_name} TO #{column_name}"
      execute "ALTER TABLE #{TABLE_NAME} RENAME COLUMN #{temp_name} TO #{convert_name}"

      # Reset the trigger function
      function_name = Gitlab::Database::UnidirectionalCopyTrigger.on_table(TABLE_NAME).name(column[:old_name],
        column[:name])
      execute "ALTER FUNCTION #{quote_table_name(function_name)} RESET ALL"
    end

    # Update sequence ownership and defaults
    execute "ALTER SEQUENCE merge_requests_id_seq OWNED BY #{TABLE_NAME}.id"
    change_column_default TABLE_NAME, :id, -> { "nextval('merge_requests_id_seq'::regclass)" }
    change_column_default TABLE_NAME, :id_convert_to_bigint, 0

    # Swap primary key constraint
    drop_constraint(TABLE_NAME, PRIMARY_KEY[:name], cascade: true)
    add_primary_key_using_index(TABLE_NAME, PRIMARY_KEY[:name], PRIMARY_KEY[:new_index][:name])

    # Remove old integer indexes and rename new ones
    remove_integer_indexes_and_rename_bigint
  end

  def remove_integer_indexes_and_rename_bigint
    # Remove old foreign keys (if still present) and rename new ones
    FOREIGN_KEYS.each do |fk_metadata|
      if fk_metadata[:source_table] == TABLE_NAME
        # For FKs where merge_requests is the source table
        remove_foreign_key_if_exists(
          fk_metadata[:source_table],
          fk_metadata[:target_table],
          column: fk_metadata[:column].first.to_s.gsub('_convert_to_bigint', '')
        )
      else
        # For FKs where merge_requests is the target table
        remove_foreign_key_if_exists(
          fk_metadata[:source_table],
          TABLE_NAME,
          column: fk_metadata[:column].first
        )
      end

      # Rename the temporary FK name to the final name
      rename_constraint(fk_metadata[:source_table], tmp_name(fk_metadata), fk_metadata[:name])
    end

    # Rename all bigint indexes to their final names
    columns_to_process = COLUMNS.pluck(:old_name).reject { |col| col == :id }
    columns_to_process.each do |column|
      # Get the index names
      bigint_idx_name = bigint_index_name(TABLE_NAME, column)
      old_idx_name = "index_#{TABLE_NAME}_on_#{column}"

      # If the old index still exists, remove it
      remove_index TABLE_NAME, name: old_idx_name if index_exists?(TABLE_NAME, column, name: old_idx_name) # rubocop:disable Migration/RemoveIndex -- remove the existing index

      # If the bigint index exists, rename it to the original name
      if index_exists?(TABLE_NAME, "#{column}_convert_to_bigint", name: bigint_idx_name)
        rename_index TABLE_NAME, bigint_idx_name, old_idx_name
      end
    end
  end

  def tmp_name(fk_metadata)
    "#{fk_metadata[:name]}_tmp"
  end
end
