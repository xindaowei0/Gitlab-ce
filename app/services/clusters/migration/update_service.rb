# frozen_string_literal: true

module Clusters
  module Migration
    class UpdateService
      attr_reader :cluster, :clusterable, :current_user, :issue_url

      def initialize(cluster, clusterable:, current_user:, issue_url:)
        @cluster = cluster
        @clusterable = clusterable
        @current_user = current_user
        @issue_url = issue_url
      end

      def execute
        return error_response(message: _('Feature disabled')) unless feature_enabled?
        return error_response(message: _('Unauthorized')) unless current_user.can?(:admin_cluster, cluster)
        return error_response(message: s_('ClusterIntegration|No migration found')) unless migration.present?

        issue = extract_issue_from_url(issue_url)
        return error_response(message: s_('ClusterIntegration|Invalid issue URL')) unless issue

        migration.issue = issue

        if migration.save
          ServiceResponse.success(payload: { migration: migration })
        else
          error_response(message: migration.errors.full_messages)
        end
      end

      private

      def migration
        @migration ||= cluster.agent_migration
      end

      def extract_issue_from_url(url)
        return unless url.present?

        begin
          uri = URI.parse(url)
          match = uri.path.match(%r{\Ahttps?://[^/]+/(?<project_path>[^/]+/[^/]+)(?:/-)?/issues/(?<issue_iid>\d+)\z})
          return unless match

          project_path = match[1]
          issue_iid = match[2].to_i

          project = ::Project.find_by_full_path(project_path)
          return unless project && can?(current_user, :read_project, project)

          issue = ::Issue.find_by_id(project: project, iid: issue_iid)
          return unless issue && can?(current_user, :read_issue, issue)

          issue
        rescue URI::InvalidURIError, StandardError
          nil
        end
      end

      def feature_enabled?
        Feature.enabled?(:cluster_agent_migrations, clusterable)
      end

      def error_response(message:)
        ServiceResponse.error(message: message)
      end
    end
  end
end
