# frozen_string_literal: true

class InvokeLfkWorkerMultipleTimes < Gitlab::Database::Migration[2.3]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '18.3'

  def up
    # Invoke the LFK worker multiple times to test cleanup of orphaned records
    say "Invoking LooseForeignKeys::MergeRequestDiffCommitCleanupWorker multiple times...", subitem: true

    # Run the worker multiple times to process cleanup
    5.times do |i|
      say_with_time "Running LFK worker iteration #{i + 1}" do
        worker = LooseForeignKeys::MergeRequestDiffCommitCleanupWorker.new
        worker.perform

        say "LFK worker completed iteration #{i + 1}", subitem: true
      rescue StandardError => e
        say "Error in iteration #{i + 1}: #{e.message}", subitem: true
        raise e
      end
    end

    say "LFK worker cleanup process completed - 5 iterations finished", subitem: true
  end

  def down
    # This is a test migration - no rollback needed
    say "This is a test migration for LFK worker invocation - no rollback implemented"
  end
end
