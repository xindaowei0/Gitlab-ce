# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class CreatedToFail < BatchedMigrationJob
      # operation_name :my_operation # This is used as the key on collecting metrics
      # scope_to ->(relation) { relation.where(column: "value") }
      feature_category :database

      def perform
        each_sub_batch do |sub_batch|
          raise 'boom'
        end
      end
    end
  end
end
