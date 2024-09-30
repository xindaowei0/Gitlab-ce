# frozen_string_literal: true

module Gitlab
  module BackgroundMigration
    class CreateMissingExternalLinksForVulnerabilities < BatchedMigrationJob
      operation_name :create_missing_external_issue_links_for_vulnerabilities
      scope_to ->(relation) {
        relation
        .joins(%(
          INNER JOIN integrations ON integrations.project_id = projects.id
            AND integrations.type_new = 'Integrations::Jira' AND integrations.active = true
          INNER JOIN project_settings ON project_settings.project_id = projects.id
            AND project_settings.has_vulnerabilities = true
        ))
      }
      feature_category :vulnerability_management

      class Project < ::ApplicationRecord
        self.table_name = 'projects'

        has_many :vulnerabilities
        has_one :jira_integration, class_name: 'Integrations::Jira'
        belongs_to :creator, class_name: 'User'
      end

      class JiraIssuesFinder
        def initialize(project)
          @project = project
          @jira_integration = project.jira_integration
          @client = @jira_integration.client
        end

        def execute(page, per_page)
          return ServiceResponse.success(payload: empty_payload) unless @jira_integration&.active?

          jql = build_jql
          start_at = (page - 1) * per_page
          url = "#{context_path}/rest/api/2/search?jql=#{CGI.escape(jql)}&startAt=#{start_at}&maxResults=#{per_page}&fields=description" # rubocop:disable Layout/LineLength -- Whole URL is too long
          request(url)
        end

        private

        def request(url)
          response = @client.get(url)

          ServiceResponse.success(payload: {
            issues: map_issues(response["issues"]),
            is_last: last?(response)
          })
        end

        def build_jql
          [
            jql_filters,
            order_by
          ].compact_blank.join(' ')
        end

        def jql_filters
          [
            by_project,
            by_description
          ].compact.join(' AND ')
        end

        def by_project
          project_keys = @jira_integration.project_keys
          return if project_keys.blank?

          %(project in \(#{escape_quotes(project_keys.join(','))}\))
        end

        def by_description
          %(description ~ "Issue created from vulnerability")
        end

        def order_by
          %(order by created DESC)
        end

        def map_issues(issues)
          issues.map { |v| JIRA::Resource::Issue.build(@client, v) }
        end

        def empty_payload
          { issues: [], is_last: true }
        end

        def last?(response)
          response["total"].to_i <= response["startAt"].to_i + response["issues"].size
        end

        def context_path
          @client.options[:context_path].to_s
        end

        def escape_quotes(param)
          param.gsub('\\', '\\\\\\').gsub('"', '\\"')
        end
      end

      def perform
        each_sub_batch do |sub_batch|
          Project.id_in(sub_batch).includes(:creator).find_each do |project|
            page = 1
            per_page = 100
            jira_issues_finder = JiraIssuesFinder.new(project)
            loop do
              response = jira_issues_finder.execute(page, per_page)

              response.payload[:issues].each do |jira_issue|
                create_missing_external_issue_links(jira_issue, project)
              end

              break if response.payload[:is_last]

              page += 1
            end
          end
        end
      end

      private

      def create_missing_external_issue_links(jira_issue, project)
        # Check if the jira issue was created from a vulnerability (based on the description)
        # and extract the vulnerability ID from description
        issue_description = jira_issue.fields["description"]
        return unless issue_description&.include?('Issue created from vulnerability')

        vulnerability_id = extract_vulnerability_id(issue_description)
        return unless vulnerability_id

        vulnerability = project.vulnerabilities.find_by_id(vulnerability_id)
        return unless vulnerability

        return if vulnerability.external_issue_links.any? { |issue_link| issue_link.external_type == 'jira' }

        Vulnerabilities::ExternalIssueLink.create(
          author: project.creator,
          vulnerability: vulnerability,
          link_type: Vulnerabilities::ExternalIssueLink.link_types[:created],
          external_type: 'jira',
          external_project_key: project.jira_integration.project_key,
          external_issue_key: jira_issue.id
        )
      end

      def extract_vulnerability_id(string)
        match = string.match(%r{/-/security/vulnerabilities/(\d+)})
        match ? match[1].to_i : nil
      end
    end
  end
end
