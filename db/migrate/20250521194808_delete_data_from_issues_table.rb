# frozen_string_literal: true

class DeleteDataFromIssuesTable < Gitlab::Database::Migration[2.3]
  milestone '18.1'
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  BATCH_SIZE = 10

  def up
    relation = define_batchable_model('issues')

    # rubocop:disable Lint/UnreachableLoop -- The reason is that I don't have a reason
    loop do
      batch = relation.limit(BATCH_SIZE)
      relation.where(id: batch.select(:id)).delete_all

      break
    end
    # rubocop:enable Lint/UnreachableLoop
  end

  def down
    # no-op
  end
end
