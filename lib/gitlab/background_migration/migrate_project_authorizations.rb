# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class MigrateProjectAuthorizations < BatchedMigrationJob
      operation_name :migrate
      feature_category :user_management

      DEST_TABLE = 'project_authorizations_for_migration'

      def perform
        each_sub_batch do |relation|
          connection.execute(insert_query(relation))
        end
      end

      def insert_query(relation)
        # If there is a conflicting row in `project_authorizations_for_migration`,
        # the write was forwarded by the trigger on `project_authorizations`. This
        # means the conflicting row is more recent than the row in this batch, which
        # is why ON CONFLICT DO NOTHING
        <<~SQL
          WITH deduplicated AS (
            SELECT
              project_id,
              user_id,
              MIN(access_level)::smallint AS access_level
            FROM (#{relation.to_sql}) AS batch
            GROUP BY project_id, user_id
          )
          INSERT INTO #{DEST_TABLE} (project_id, user_id, access_level)
          SELECT project_id, user_id, access_level
          FROM deduplicated
          ON CONFLICT (project_id, user_id) DO NOTHING
        SQL
      end
    end
  end
end
