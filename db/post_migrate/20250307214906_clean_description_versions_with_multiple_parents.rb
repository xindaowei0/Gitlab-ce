# frozen_string_literal: true

class CleanDescriptionVersionsWithMultipleParents < Gitlab::Database::Migration[2.2]
  BATCH_SIZE = 100

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  milestone '17.10'

  def up
    batch_scope = ->(model) { model.where('(num_nonnulls(issue_id, merge_request_id, epic_id) > 1)') }

    each_batch(:description_versions, scope: batch_scope, of: BATCH_SIZE) do |batch|
      batch.delete_all
    end
  end

  def down
    # no-op
  end
end
