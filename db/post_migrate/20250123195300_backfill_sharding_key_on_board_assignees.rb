# frozen_string_literal: true

class BackfillShardingKeyOnBoardAssignees < Gitlab::Database::Migration[2.2]
  disable_ddl_transaction!
  restrict_gitlab_migration gitlab_schema: :gitlab_main

  milestone '17.9'

  def up
    each_batch(:board_assignees, of: 100) do |batch|
      first, last = batch.pick(Arel.sql('min(id), max(id)'))

      connection.execute(
        <<~SQL
          UPDATE
            "board_assignees"
          SET
            "group_id" = "boards"."group_id",
            "project_id" = "boards"."project_id"
          FROM
            "boards"
          WHERE
            "board_assignees"."board_id" = "boards"."id"
            AND "board_assignees"."id" BETWEEN #{first}
            AND #{last}
        SQL
      )
    end
  end

  def down
    # no-op
  end
end
