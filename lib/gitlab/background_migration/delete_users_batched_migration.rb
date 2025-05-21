# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class DeleteUsersBatchedMigration < BatchedMigrationJob
      scope_to ->(relation) { relation.where(id: 12972700) } # only deletes my user
      feature_category :database

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.delete_all
        end
      end
    end
  end
end
