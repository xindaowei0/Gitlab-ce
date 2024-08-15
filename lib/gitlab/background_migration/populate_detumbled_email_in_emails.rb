# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class PopulateDetumbledEmailInEmails < BatchedMigrationJob
      scope_to ->(relation) { relation.where(detumbled_email: nil) }
      operation_name :populate_detumbled_email
      feature_category :user_management

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |email|
            email.update!(detumbled_email: ::Gitlab::Utils::Email.normalize_email(email.email))
          end
        end
      end
    end
  end
end
