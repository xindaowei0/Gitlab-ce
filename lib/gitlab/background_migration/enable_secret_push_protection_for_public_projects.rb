# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class EnableSecretPushProtectionForPublicProjects < BatchedMigrationJob
      operation_name :enable_secret_push_protection_for_public_projects

      feature_category :secret_detection

      # GitLab-owned namespace paths that should be excluded from this migration
      GITLAB_OWNED_NAMESPACES = %w[
        charts
        components
        gitlab-com
        gitlab-community
        gitlab-cookbooks
        gitlab-data
        gitlab-dependency-committees
        gitlab-examples
        gitlab-org
        gitlab-private
        gitlab-renovate-forks
        gitlab-security-oss
        gitlab-sirt
        gitlab-support-readiness
        issue-reproduce
        pages
        security-pages
      ].freeze

      # rubocop:disable Database/AvoidScopeTo -- supporting index: ...
      # Scope to public projects with public repositories, excluding GitLab-owned namespaces
      scope_to ->(relation) do
        relation
          .joins('INNER JOIN namespaces ON projects.namespace_id = namespaces.id')
          .joins('INNER JOIN project_features ON projects.id = project_features.project_id')
          .where(visibility_level: Gitlab::VisibilityLevel::PUBLIC)
          .where(project_features: { repository_access_level: ProjectFeature::ENABLED })
          .where.not(namespaces: { path: GITLAB_OWNED_NAMESPACES })
      end
      # rubocop:enable Database/AvoidScopeTo

      def perform
        each_sub_batch do |sub_batch|
          process_batch(sub_batch)
        end
      end

      private

      def process_batch(projects_batch)
        # Get project IDs from the batch
        project_ids = projects_batch.pluck(:id)
        return if project_ids.empty?

        # Find existing security settings for these projects
        existing_settings = connection.execute(<<~SQL)
          SELECT project_id, secret_push_protection_enabled
          FROM project_security_settings
          WHERE project_id IN (#{project_ids.join(',')})
        SQL

        existing_settings_map = existing_settings.to_h do |row|
          [row['project_id'], row['secret_push_protection_enabled']]
        end

        projects_to_update = []
        security_settings_to_create = []

        project_ids.each do |project_id|
          if existing_settings_map.key?(project_id)
            # Project has security setting - update if SPP is not enabled
            projects_to_update << project_id unless existing_settings_map[project_id]
          else
            # Project doesn't have security setting - create one with SPP enabled
            security_settings_to_create << project_id
          end
        end

        # Bulk create security settings for projects that don't have them
        create_security_settings(security_settings_to_create) if security_settings_to_create.any?

        # Bulk update existing security settings
        return unless projects_to_update.any?

        connection.execute(<<~SQL)
          UPDATE project_security_settings
          SET secret_push_protection_enabled = true, updated_at = NOW()
          WHERE project_id IN (#{projects_to_update.join(',')})
        SQL
      end

      def create_security_settings(records_to_create)
        values = records_to_create.map do |project_id|
          "(#{project_id}, true, NOW(), NOW())"
        end.join(',')

        connection.execute(<<~SQL)
          INSERT INTO project_security_settings
          (project_id, secret_push_protection_enabled, created_at, updated_at)
          VALUES #{values}
          ON CONFLICT (project_id) DO NOTHING
        SQL
      end
    end
  end
end
