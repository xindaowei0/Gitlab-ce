# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/migration_style_guide.html
# for more information on how to write migrations for GitLab.

class CreateMergeRequestsApprovalMergeRequestRules < Gitlab::Database::Migration[2.2]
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
    create_table :merge_requests_approval_merge_request_rules do |t|
      t.belongs_to :merge_requests_approval_rule, foreign_key: true, index: { name: 'index_approval_merge_request_rules_on_approval_rule_id' }
      t.belongs_to :merge_request, foreign_key: true, index: { name: 'index_approval_merge_request_rule_on_merge_request' }

      t.timestamps_with_timezone null: false
    end
  end
end
