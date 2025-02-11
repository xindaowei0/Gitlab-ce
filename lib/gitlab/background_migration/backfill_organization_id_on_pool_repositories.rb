# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillOrganizationIdOnPoolRepositories < BatchedMigrationJob
      operation_name :backfill_organization_id_on_pool_repositories
      feature_category :source_code_management

      class Project < ::ApplicationRecord
        self.table_name = 'projects'
      end

      module Organizations
        class Organization < ::ApplicationRecord
          self.table_name = 'organizations'
        end
      end

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.each do |pool_repository|
            organization_id = if pool_repository.source_project_id
                                Project.find_by(id: pool_repository.source_project_id)&.organization_id
                              else
                                Organizations::Organization.first.id
                              end

            pool_repository.update_column(:organization_id, organization_id)
          end
        end
      end
    end
  end
end
