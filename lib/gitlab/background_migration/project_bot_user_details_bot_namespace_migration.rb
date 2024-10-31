# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class ProjectBotUserDetailsBotNamespaceMigration < BatchedMigrationJob
      operation_name :backfill_bot_namespace_id
      scope_to ->(relation) do
        relation.where(bot_namespace_id: nil)
      end

      feature_category :system_access

      def perform
        each_sub_batch do |sub_batch|
          UserDetail.connection.execute(
            <<~SQL
              WITH user_namespaces AS (
                  SELECT
                      DISTINCT ON ( u.id )
                      u.id AS user_id,
                      COALESCE(
                          gm.source_id,
                          p.project_namespace_id
                      ) AS namespace_id
                  FROM
                      users AS u
                      LEFT JOIN members AS gm ON gm.type = 'GroupMember' AND gm.user_id = u.id
                      LEFT JOIN members AS pm ON pm.type = 'ProjectMember' AND pm.user_id = u.id
                      LEFT JOIN projects AS p ON pm.source_id = p.id
                  WHERE
                    u.user_type = 6
                    AND u.id IN (#{sub_batch.select(:user_id).to_sql})
              )
              UPDATE user_details AS ud
              SET
                  bot_namespace_id = un.namespace_id
              FROM
                  user_namespaces AS un
              WHERE
                  ud.user_id = un.user_id
            SQL
          )
        end
      end
    end
  end
end
