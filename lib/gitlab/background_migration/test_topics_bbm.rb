# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class TestTopicsBbm < BatchedMigrationJob
      operation_name :update_all
      feature_category :database

      def perform
        connection.execute('SELECT 1 FROM topics;')
      end
    end
  end
end
