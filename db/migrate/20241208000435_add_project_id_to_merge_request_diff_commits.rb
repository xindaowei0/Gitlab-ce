# frozen_string_literal: true

class AddProjectIdToMergeRequestDiffCommits < Gitlab::Database::Migration[2.2]
  include Gitlab::Database::SchemaHelpers
  include Gitlab::Database::PartitioningMigrationHelpers::TableManagementHelpers

  milestone '17.7'

  SOURCE_TABLE = :merge_request_diff_commits
  TARGET_TABLE = :merge_request_diff_commits_b5377a7a34
  UNIQUE_KEY = [:merge_request_diff_id, :relative_order].freeze

  def up
    add_column SOURCE_TABLE, :project_id, :bigint, if_not_exists: true
    drop_sync_trigger(SOURCE_TABLE)
    create_trigger_to_sync_tables(SOURCE_TABLE, TARGET_TABLE, UNIQUE_KEY)
  end

  def down
    remove_column SOURCE_TABLE, :project_id

    drop_sync_trigger(SOURCE_TABLE)

    function_name = object_name(SOURCE_TABLE, 'table_sync_function')
    trigger_name = object_name(SOURCE_TABLE, 'table_sync_trigger')

    create_trigger_function(function_name, replace: false) do
      <<~SQL
        IF (TG_OP = 'DELETE') THEN
          DELETE FROM merge_request_diff_commits_b5377a7a34 where merge_request_diff_id = OLD.merge_request_diff_id AND relative_order = OLD.relative_order;
        ELSIF (TG_OP = 'UPDATE') THEN
          UPDATE merge_request_diff_commits_b5377a7a34
          SET authored_date = NEW.authored_date,
            committed_date = NEW.committed_date,
            sha = NEW.sha,
            message = NEW.message,
            trailers = NEW.trailers,
            commit_author_id = NEW.commit_author_id,
            committer_id = NEW.committer_id
          WHERE merge_request_diff_commits_b5377a7a34.merge_request_diff_id = NEW.merge_request_diff_id AND merge_request_diff_commits_b5377a7a34.relative_order = NEW.relative_order;
        ELSIF (TG_OP = 'INSERT') THEN
          INSERT INTO merge_request_diff_commits_b5377a7a34 (authored_date,
            committed_date,
            sha,
            message,
            trailers,
            commit_author_id,
            committer_id,
            merge_request_diff_id,
            relative_order)
          VALUES (NEW.authored_date,
            NEW.committed_date,
            NEW.sha,
            NEW.message,
            NEW.trailers,
            NEW.commit_author_id,
            NEW.committer_id,
            NEW.merge_request_diff_id,
            NEW.relative_order);
        END IF;
        RETURN NULL;
      SQL
    end

    create_comment('FUNCTION', function_name, "Partitioning migration: table sync for #{SOURCE_TABLE} table")

    create_sync_trigger(SOURCE_TABLE, trigger_name, function_name)
  end
end
