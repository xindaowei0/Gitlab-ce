# frozen_string_literal: true

class BackfillCiPartitionCurrentTimestamps < Gitlab::Database::Migration[2.3]
  milestone '18.9'

  restrict_gitlab_migration gitlab_schema: :gitlab_ci

  def up
    execute(<<~SQL)
      UPDATE ci_partitions
        SET
          current_from = COALESCE(
<<<<<<< HEAD
            (
              SELECT created_at FROM p_ci_builds WHERE partition_id = ci_partitions.id ORDER BY id LIMIT 1
            ),
=======
            (SELECT updated_at FROM ci_partitions prev
            WHERE prev.id = ci_partitions.id - 1),
>>>>>>> 98d574c8e365 (Add current_from, current_until to ci_partitions)
            created_at
          )
        WHERE current_from IS NULL AND status IN (2, 3);
    SQL

    execute(<<~SQL)
      UPDATE ci_partitions
        SET
<<<<<<< HEAD
          current_until = (
            SELECT current_from FROM ci_partitions AS next_partition WHERE next_partition.id > ci_partitions.id ORDER BY next_partition.id LIMIT 1
          )
=======
          current_until = updated_at
>>>>>>> 98d574c8e365 (Add current_from, current_until to ci_partitions)
        WHERE current_until IS NULL AND status = 3;
    SQL
  end

  def down
    # No down migration needed as we're just populating data
  end
end
