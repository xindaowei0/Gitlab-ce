# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class BackfillOrganizationIdKeys < BatchedMigrationJob
      operation_name :backfill_keys_organization_id
      feature_category :system_access

      def perform
        each_sub_batch do |sub_batch|
          backfill_organization_id(sub_batch)
        end
      end

      private

      def backfill_organization_id(keys_batch)
        ssh_keys = keys_batch.where(type: [nil, 'Key']).where.not(user_id: nil)
        backfill_ssh_keys(ssh_keys)

        deploy_keys = keys_batch.where(type: 'DeployKey')
        backfill_deploy_keys(deploy_keys)

        orphaned_deploy_keys = keys_batch
          .where(type: 'DeployKey')
          .where("NOT EXISTS (SELECT 1 FROM deploy_keys_projects WHERE deploy_keys_projects.deploy_key_id = keys.id)")

        backfill_orphaned_deploy_keys(orphaned_deploy_keys)
      end

      def backfill_ssh_keys(ssh_keys)
        ssh_keys_with_org = ssh_keys
          .joins("INNER JOIN users ON users.id = keys.user_id")
          .select("keys.id, users.organization_id")

        update_keys_organization_id(ssh_keys_with_org)
      end

      def backfill_deploy_keys(deploy_keys)
        deploy_keys_with_org = deploy_keys
          .joins(<<~SQL)
            INNER JOIN deploy_keys_projects ON deploy_keys_projects.deploy_key_id = keys.id
            INNER JOIN projects ON projects.id = deploy_keys_projects.project_id
          SQL
          .where.not(projects: { organization_id: nil })
          .select("DISTINCT ON (keys.id) keys.id, projects.organization_id")
          .order("keys.id, deploy_keys_projects.id")

        update_keys_organization_id(deploy_keys_with_org)
      end

      def backfill_orphaned_deploy_keys(orphaned_keys)
        # Orphaned deploy keys have no project association, so we assign them to the default organization.
        # This is acceptable in a one-time backfill migration as it only affects legacy orphaned records.
        orphaned_keys.where(organization_id: nil).update_all(
          organization_id: ::Organizations::Organization.first.id # rubocop:disable Gitlab/PreventOrganizationFirst -- Backfilling orphaned deploy keys to default organization
        )
      end

      def update_keys_organization_id(keys_with_org)
        return if keys_with_org.empty?

        values = keys_with_org.map do |key_data|
          "(#{key_data.id}, #{key_data.organization_id})"
        end.join(', ')

        connection.execute(<<~SQL)
          UPDATE keys
          SET organization_id = v.organization_id
          FROM (VALUES #{values}) AS v(id, organization_id)
          WHERE keys.id = v.id
            AND keys.organization_id IS NULL
        SQL
      end
    end
  end
end
