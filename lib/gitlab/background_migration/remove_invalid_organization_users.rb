# frozen_string_literal: true

# See https://docs.gitlab.com/ee/development/database/batched_background_migrations.html
# for more information on how to use batched background migrations

# Update below commented lines with appropriate values.

module Gitlab
  module BackgroundMigration
    class RemoveInvalidOrganizationUsers < BatchedMigrationJob
      operation_name :remove_invalid_organization_users
      # scope_to ->(relation) { relation.where(column: "value") }
      feature_category :organization

      class OrganizationUser < ::ApplicationRecord
        self.table_name = 'organization_users'
      end

      class Organization < ::ApplicationRecord
        self.table_name = 'organizations'
      end

      class User < ::ApplicationRecord
        self.table_name = 'users'
      end

      def perform
        each_sub_batch do |sub_batch|
          user_ids = sub_batch.pluck(:user_id)
          organization_ids = sub_batch.pluck(:organization_id)
          record_ids = sub_batch.pluck(:id)

          valid_user_ids = User.where(id: user_ids).pluck(:id)
          valid_organization_ids = Organization.where(id: organization_ids).pluck(:id)

          invalid_user_ids = user_ids - valid_user_ids
          invalid_organization_ids = organization_ids - valid_organization_ids

          OrganizationUser.where(id: record_ids, user_id: invalid_user_ids).delete_all
          OrganizationUser.where(id: record_ids, organization_id: invalid_organization_ids).delete_all
        end
      end
    end
  end
end
