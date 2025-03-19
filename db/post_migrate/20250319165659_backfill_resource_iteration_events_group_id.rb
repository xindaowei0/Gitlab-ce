# frozen_string_literal: true

class BackfillResourceIterationEventsGroupId < Gitlab::Database::Migration[2.2]
  BATCH_SIZE = 100

  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.11'

  def up
    each_batch(:resource_iteration_events, of: BATCH_SIZE) do |batch|
      connection.execute(
        <<~SQL
          UPDATE
            "resource_iteration_events"
          SET
            "group_id" = "sprints"."group_id"
          FROM
            "sprints"
          WHERE
            "resource_iteration_events"."iteration_id" = "iterations"."id"
            AND "resource_iteration_events"."id" IN (#{batch.select(:id).to_sql})
        SQL
      )
    end
  end

  def down
    # no-op
  end
end
