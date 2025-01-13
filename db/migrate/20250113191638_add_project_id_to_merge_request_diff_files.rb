# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class AddProjectIdToMergeRequestDiffFiles < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::SchemaHelpers
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  disable_ddl_transaction!

  milestone '17.9'

  SOURCE_TABLE = :merge_request_diff_files
  TARGET_TABLE = :merge_request_diff_files_99208b8fac
  UNIQUE_KEY = [:merge_request_diff_id, :relative_order].freeze
  INDEX_NAME = 'index_merge_request_diff_files_on_project_id'

  def up
    add_column SOURCE_TABLE, :project_id, :bigint, if_not_exists: true
    add_concurrent_foreign_key SOURCE_TABLE, :projects, column: :project_id, on_delete: :cascade
    add_concurrent_index SOURCE_TABLE, :project_id, name: INDEX_NAME

    drop_sync_trigger(SOURCE_TABLE)

    create_trigger_to_sync_tables(SOURCE_TABLE, TARGET_TABLE, UNIQUE_KEY)
  end

  def down
    with_lock_retries do
      remove_foreign_key SOURCE_TABLE, column: :project_id
    end

    remove_concurrent_index_by_name SOURCE_TABLE, INDEX_NAME
    remove_column SOURCE_TABLE, :project_id

    drop_sync_trigger(SOURCE_TABLE)

    function_name = object_name(SOURCE_TABLE, 'table_sync_function')
    trigger_name = object_name(SOURCE_TABLE, 'table_sync_trigger')

    # Recreate existing trigger function
    #
    create_trigger_function(function_name, replace: false) do
      <<~SQL
        IF (TG_OP = 'DELETE') THEN
          DELETE FROM merge_request_diff_files_99208b8fac where "merge_request_diff_id" = OLD."merge_request_diff_id" AND "relative_order" = OLD."relative_order";
        ELSIF (TG_OP = 'UPDATE') THEN
          UPDATE merge_request_diff_files_99208b8fac
          SET "new_file" = NEW."new_file",
            "renamed_file" = NEW."renamed_file",
            "deleted_file" = NEW."deleted_file",
            "too_large" = NEW."too_large",
            "a_mode" = NEW."a_mode",
            "b_mode" = NEW."b_mode",
            "new_path" = NEW."new_path",
            "old_path" = NEW."old_path",
            "diff" = NEW."diff",
            "binary" = NEW."binary",
            "external_diff_offset" = NEW."external_diff_offset",
            "external_diff_size" = NEW."external_diff_size",
            "generated" = NEW."generated"
          WHERE merge_request_diff_files_99208b8fac."merge_request_diff_id" = NEW."merge_request_diff_id" AND merge_request_diff_files_99208b8fac."relative_order" = NEW."relative_order";
        ELSIF (TG_OP = 'INSERT') THEN
          INSERT INTO merge_request_diff_files_99208b8fac ("new_file",
            "renamed_file",
            "deleted_file",
            "too_large",
            "a_mode",
            "b_mode",
            "new_path",
            "old_path",
            "diff",
            "binary",
            "external_diff_offset",
            "external_diff_size",
            "generated",
            "merge_request_diff_id",
            "relative_order")
          VALUES (NEW."new_file",
            NEW."renamed_file",
            NEW."deleted_file",
            NEW."too_large",
            NEW."a_mode",
            NEW."b_mode",
            NEW."new_path",
            NEW."old_path",
            NEW."diff",
            NEW."binary",
            NEW."external_diff_offset",
            NEW."external_diff_size",
            NEW."generated",
            NEW."merge_request_diff_id",
            NEW."relative_order");
        END IF;
        RETURN NULL;
      SQL
    end

    create_comment('FUNCTION', function_name, "Partitioning migration: table sync for #{SOURCE_TABLE} table")

    create_sync_trigger(SOURCE_TABLE, trigger_name, function_name)
  end
end
