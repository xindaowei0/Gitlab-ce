# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillOrganizationPlaceholderUsers < BatchedMigrationJob
      operation_name :backfill_organization_placeholder_users

      # rubocop:disable Database/AvoidScopeTo -- All columns are indexed
      scope_to ->(relation) {
        relation.where(user_type: HasUserType::USER_TYPES[:placeholder], created_at: Date.parse('2025-02-01')..)
      }
      # rubocop:enable Database/AvoidScopeTo
      feature_category :organization

      class OrganizationUser < ::ApplicationRecord
        self.table_name = 'organization_users'
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |user|
            OrganizationUser.find_or_create_by(user_id: user.id, organization_id: 1) do |r|
              r.access_level = Gitlab::Access::GUEST
            end
          end
        end
      end
    end
  end
end
