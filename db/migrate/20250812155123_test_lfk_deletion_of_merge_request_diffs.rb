# frozen_string_literal: true

class TestLfkDeletionOfMergeRequestDiffs < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '18.3'

  def up
    # Delete a subset of merge_request_diffs to test LFK deletion
    # This should trigger loose foreign key cleanup of associated merge_request_diff_commits
    say "Testing LFK deletion by removing merge_request_diffs...", subitem: true

    say_with_time "Deleting specific merge_request_diffs for LFK testing" do
      # Delete by specific IDs to avoid full table scans
      # Get some IDs first using indexed query
      ids_to_delete = execute(<<~SQL).pluck('id')
        SELECT id FROM merge_request_diffs#{' '}
        WHERE created_at < NOW() - INTERVAL '1 year'#{' '}
        LIMIT 50
      SQL

      if ids_to_delete.any?
        deleted_count = execute(<<~SQL).cmd_tuples
          DELETE FROM merge_request_diffs#{' '}
          WHERE id IN (#{ids_to_delete.join(',')})
        SQL
        say "Deleted #{deleted_count} merge_request_diffs", subitem: true
        deleted_count
      else
        say "No old records found to delete", subitem: true
        0
      end
    end

    say "Note: Orphaned merge_request_diff_commits will be cleaned up by LFK worker", subitem: true
  end

  def down
    # This is a test migration - no rollback needed
    say "This is a test migration for LFK cleanup - no rollback implemented"
  end
end
