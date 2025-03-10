# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillOrganizationIdOnForkNetworks < BatchedMigrationJob
      operation_name :backfill_organization_id_on_fork_networks
      feature_category :source_code_management

      class Project < ::ApplicationRecord
        self.table_name = 'projects'
      end

      module Organizations
        class Organization < ::ApplicationRecord
          self.table_name = 'organizations'
        end
      end

      class ForkNetworkMember < ::ApplicationRecord
        self.table_name = 'fork_network_members'
      end

      def perform
        default_organization_id = Organizations::Organization.first.id

        each_sub_batch do |sub_batch|
          sub_batch.each do |fork_network|
            organization_id = if fork_network.root_project_id
                                Project.find_by(id: fork_network.root_project_id)&.organization_id
                              elsif ForkNetworkMember.where(fork_network_id: fork_network.id).any?
                                project_ids = existing_fork_network_member_project_ids(fork_network)
                                Project.where(id: project_ids).first&.organization_id
                              else
                                default_organization_id
                              end

            fork_network.update_column(:organization_id, organization_id)
          end
        end
      end

      def existing_fork_network_member_project_ids(fork_network)
        ForkNetworkMember.where(fork_network_id: fork_network.id).pluck(:project_id)
      end
    end
  end
end
