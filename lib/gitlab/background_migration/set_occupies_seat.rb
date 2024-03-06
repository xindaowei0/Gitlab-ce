# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class SetOccupiesSeat < BatchedMigrationJob
      operation_name :set_occupies_seat

      scope_to ->(relation) do
        query = 'admin_cicd_variables = true OR ' \
                'admin_group_member = true OR ' \
                'admin_merge_request = true OR ' \
                'admin_terraform_state = true OR ' \
                'admin_vulnerability = true OR ' \
                'archive_project = true OR ' \
                'manage_group_access_tokens = true OR ' \
                'manage_project_access_tokens = true OR ' \
                'read_dependency = true OR ' \
                'read_vulnerability = true OR ' \
                'remove_group = true OR ' \
                'remove_project = true'

        relation.where(query)
      end

      feature_category :system_access

      def perform
        each_sub_batch do |sub_batch|
          sub_batch.update_all(occupies_seat: true)
        end
      end
    end
  end
end
