# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillDeployTokensShardingKey < BatchedMigrationJob
      operation_name :backfill_deploy_tokens_sharding_keys
      feature_category :continuous_delivery

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.connection.execute <<~SQL
            UPDATE deploy_tokens
            SET project_id = project_deploy_tokens.project_id
            FROM project_deploy_tokens
            WHERE deploy_tokens.id = project_deploy_tokens.deploy_token_id
            AND deploy_tokens.id IN (#{sub_batch.select(:id).to_sql})
          SQL

          sub_batch.connection.execute <<~SQL
            UPDATE deploy_tokens
            SET group_id = group_deploy_tokens.group_id
            FROM group_deploy_tokens
            WHERE deploy_tokens.id = group_deploy_tokens.deploy_token_id
            AND deploy_tokens.id IN (#{sub_batch.select(:id).to_sql})
          SQL
        end
      end
    end
  end
end
