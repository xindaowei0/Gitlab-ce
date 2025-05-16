# frozen_string_literal: true

require 'knapsack'
require 'fileutils'
require 'json'
require_relative './helpers/duration_formatter'

module Knapsack
  module Distributors
    class BaseDistributor
      # Refine https://github.com/KnapsackPro/knapsack/blob/v1.21.1/lib/knapsack/distributors/base_distributor.rb
      # to take in account the additional filtering we do for predictive jobs.
      module BaseDistributorWithTestFiltering
        attr_reader :filter_tests

        def initialize(args = {})
          super

          @filter_tests = args[:filter_tests]
        end

        def all_tests
          @all_tests ||= begin
            pattern_tests = Dir.glob(test_file_pattern).uniq

            if filter_tests.empty?
              pattern_tests
            else
              pattern_tests & filter_tests
            end
          end.sort
        end
      end

      prepend BaseDistributorWithTestFiltering
    end
  end

  class AllocatorBuilder
    # Refine https://github.com/KnapsackPro/knapsack/blob/v1.21.1/lib/knapsack/allocator_builder.rb
    # to take in account the additional filtering we do for predictive jobs.
    module AllocatorBuilderWithTestFiltering
      attr_accessor :filter_tests

      def allocator
        Knapsack::Allocator.new({
          report: Knapsack.report.open,
          test_file_pattern: test_file_pattern,
          ci_node_total: Knapsack::Config::Env.ci_node_total,
          ci_node_index: Knapsack::Config::Env.ci_node_index,
          # Additional argument
          filter_tests: filter_tests
        })
      end
    end

    prepend AllocatorBuilderWithTestFiltering
  end
end

# A custom parallel rspec runner based on Knapsack runner
# which takes in additional option for a file containing
# list of test files.
#
# When executing RSpec in CI, the list of tests allocated by Knapsack
# will be compared with the test files listed in the file.
#
# Only the test files allocated by Knapsack and listed in the file
# would be executed in the CI node.
#
# Reference:
# https://github.com/ArturT/knapsack/blob/v1.21.1/lib/knapsack/runners/rspec_runner.rb

# rubocop:disable Lint/Syntax -- This is a testing commit and will not be merged
module Tooling
  class ParallelRSpecRunner
    include Tooling::Helpers::DurationFormatter

    # rubocop:disable Layout/LineLength -- This ia testing commit and will not be merged
    TEST_FILES = "ee/spec/controllers/projects/merge_requests_controller_spec.rb ee/spec/requests/search_controller_spec.rb ee/spec/controllers/projects_controller_spec.rb ee/spec/controllers/groups/epics_controller_spec.rb
ee/spec/requests/api/graphql/work_item_spec.rb ee/spec/requests/api/merge_request_approvals_spec.rb ee/spec/requests/groups_controller_spec.rb ee/spec/requests/api/graphql/mutations/epic_tree/reorder_spec.rb ee/spec/requests/api/vulnerability_findings_spec.rb
ee/spec/requests/api/graphql/epics/epics_spec.rb ee/spec/requests/groups/settings/domain_verification_controller_spec.rb ee/spec/requests/git_http_spec.rb ee/spec/controllers/registrations/groups_controller_spec.rb ee/spec/requests/api/graphql/secrets_management/project_secret_create_spec.rb
ee/spec/requests/api/graphql/namespace/work_item_types_spec.rb ee/spec/controllers/projects/security/vulnerability_report_controller_spec.rb ee/spec/controllers/repositories/git_http_controller_spec.rb ee/spec/requests/api/graphql/group/work_item_types_spec.rb
ee/spec/requests/projects/analytics/cycle_analytics/value_streams_controller_spec.rb ee/spec/requests/projects/dependencies_controller_spec.rb ee/spec/requests/api/graphql/mutations/notes/create/note_spec.rb ee/spec/requests/api/graphql/user/starred_projects_query_spec.rb
ee/spec/requests/groups/protected_branches_controller_spec.rb ee/spec/requests/api/ldap_group_links_spec.rb ee/spec/requests/api/graphql/boards/boards_query_spec.rb ee/spec/requests/api/graphql/mutations/compliance_management/compliance_framework/compliance_requirements/update_spec.rb
ee/spec/controllers/autocomplete_controller_spec.rb ee/spec/requests/api/ci/runner_spec.rb ee/spec/requests/api/graphql/analytics/dora/dora_scores_spec.rb ee/spec/requests/api/graphql/analytics/cycle_analytics/value_streams_spec.rb ee/spec/requests/admin/users_controller_spec.rb
ee/spec/controllers/projects/settings/repository_controller_spec.rb ee/spec/requests/api/geo_spec.rb ee/spec/requests/api/graphql/remote_development/cluster_agent/workspaces/with_project_ids_arg_spec.rb ee/spec/requests/api/graphql/mutations/dast/profiles/create_spec.rb
ee/spec/controllers/gitlab_subscriptions/subscriptions_controller_spec.rb ee/spec/requests/api/graphql/remote_development/workspaces/with_actual_states_arg_spec.rb ee/spec/controllers/groups/sso_controller_spec.rb ee/spec/requests/projects/analytics/cycle_analytics/stages_controller_spec.rb
ee/spec/requests/api/graphql/group/sbom/dependency_aggregation_spec.rb ee/spec/requests/api/graphql/gitlab_subscriptions/add_on_purchases_spec.rb ee/spec/requests/api/graphql/mutations/compliance_management/compliance_framework/compliance_requirements/create_spec.rb
ee/spec/requests/projects/pipelines_controller_spec.rb ee/spec/controllers/groups/issues_analytics_controller_spec.rb ee/spec/requests/api/graphql/product_analytics/list_visualizations_spec.rb ee/spec/requests/api/graphql/mutations/work_items/linked_items/add_spec.rb
ee/spec/controllers/projects/settings/ci_cd_controller_spec.rb ee/spec/requests/api/graphql/mutations/security_policy/unassign_security_policy_project_spec.rb ee/spec/requests/api/graphql/vulnerabilities/cve_enrichment_spec.rb
ee/spec/requests/api/graphql/mutations/issues/set_epic_spec.rb ee/spec/requests/jwt_controller_spec.rb ee/spec/controllers/groups/merge_requests_controller_spec.rb ee/spec/requests/api/graphql/mutations/compliance_management/compliance_framework/compliance_requirements_controls/create_spec.rb
ee/spec/controllers/projects/environments_controller_spec.rb ee/spec/controllers/projects/repositories_controller_spec.rb ee/spec/requests/projects/tracing_controller_spec.rb ee/spec/requests/groups/usage_quotas_spec.rb ee/spec/controllers/projects/integrations/zentao/issues_controller_spec.rb
ee/spec/requests/api/graphql/project/pipeline/security_report_finding_spec.rb ee/spec/requests/api/graphql/mutations/alert_management/http_integration/create_spec.rb ee/spec/controllers/projects/quality/test_cases_controller_spec.rb ee/spec/mailers/ci_minutes_usage_mailer_spec.rb ee/spec/requests/gitlab_subscriptions/api/internal/namespaces_spec.rb
ee/spec/requests/api/graphql/project/observability/logs_spec.rb ee/spec/requests/api/branches_spec.rb ee/spec/requests/api/graphql/mutations/iterations/cadences/create_spec.rb ee/spec/requests/api/graphql/analytics/value_stream_analytics_spec.rb ee/spec/requests/api/graphql/mutations/security/finding/create_vulnerability_spec.rb ee/spec/requests/projects/mirrors_controller_spec.rb
ee/spec/controllers/admin/geo/nodes_controller_spec.rb ee/spec/requests/api/graphql/remote_development/cluster_agent/workspaces_agent_config/with_no_args_spec.rb ee/spec/requests/api/compliance_external_controls_spec.rb ee/spec/requests/ee/projects/cycle_analytics_controller_spec.rb
ee/spec/requests/api/graphql/boards/epic_lists/update_spec.rb ee/spec/controllers/security/projects_controller_spec.rb ee/spec/requests/api/graphql/mutations/dast_scanner_profiles/delete_spec.rb ee/spec/requests/api/statistics_spec.rb ee/spec/requests/api/graphql/project/pipelines/dast_profile_spec.rb ee/spec/requests/api/graphql/audit_events/instance_external_audit_event_destination_spec.rb
ee/spec/requests/api/graphql/mutations/projects/product_analytics_project_settings_update_spec.rb ee/spec/requests/api/graphql/mutations/compliance_management/frameworks/destroy_spec.rb ee/spec/requests/api/graphql/group/epic/epic_ancestors_spec.rb ee/spec/requests/api/graphql/secrets_management/project_secrets_manager_spec.rb
ee/spec/requests/api/graphql/project/project_compliance_control_status_spec.rb ee/spec/controllers/projects/incident_management/oncall_schedules_controller_spec.rb ee/spec/requests/api/graphql/members/group_standard_roles_spec.rb ee/spec/requests/api/graphql/project/merge_request_spec.rb ee/spec/requests/api/graphql/analytics/ai_analytics/ai_metrics_spec.rb
ee/spec/requests/api/graphql/mutations/boards/lists/update_limit_metrics_spec.rb ee/spec/requests/api/graphql/mutations/boards/epic_boards/update_spec.rb ee/spec/requests/api/graphql/group/sbom/component_versions_spec.rb ee/spec/requests/api/ee/issues/post_projects_issues_spec.rb ee/spec/requests/api/graphql/mutations/requirements_management/export_requirements_spec.rb ee/spec/requests/api/snippets_spec.rb
ee/spec/controllers/projects/learn_gitlab_controller_spec.rb ee/spec/requests/projects/commit_controller_spec.rb ee/spec/requests/api/graphql/mutations/incident_management/issuable_resource_link/create_spec.rb ee/spec/requests/api/internal/suggested_reviewers_spec.rb ee/spec/requests/api/graphql/project/push_rules_spec.rb
ee/spec/requests/custom_roles/admin_push_rules/groups_request_spec.rb ee/spec/controllers/ee/uploads_controller_spec.rb ee/spec/requests/api/graphql/geo/geo_node_spec.rb ee/spec/controllers/admin/groups_controller_spec.rb ee/spec/requests/api/graphql/mutations/incident_management/escalation_policy/update_spec.rb
ee/spec/requests/api/graphql/subscriptions/ai/duo_workflows/workflow_events_updated_spec.rb ee/spec/requests/api/rubygem_packages_spec.rb ee/spec/requests/customers_dot/proxy_controller_spec.rb ee/spec/controllers/ee/groups/autocomplete_sources_controller_spec.rb ee/spec/requests/api/graphql/projects/saved_replies/update_spec.rb ee/spec/requests/api/graphql/mutations/users/abuse/namespace_bans/destroy_spec.rb
ee/spec/requests/projects_controller_spec.rb ee/spec/requests/projects/group_links_controller_spec.rb ee/spec/requests/api/graphql/mutations/incident_management/escalation_policy/destroy_spec.rb ee/spec/requests/api/graphql/cloud_connector/cloud_connector_status_spec.rb ee/spec/requests/api/graphql/groups/saved_replies/destroy_spec.rb
ee/spec/mailers/emails/user_cap_spec.rb ee/spec/requests/admin/user_permission_exports_controller_spec.rb ee/spec/controllers/concerns/gitlab_subscriptions/seat_count_alert_spec.rb ee/spec/controllers/concerns/internal_redirect_spec.rb ee/spec/mailers/gitlab_subscriptions/duo_seat_assignment_mailer_spec.rb
ee/spec/requests/oauth/geo_auth_controller_spec.rb ee/spec/requests/api/graphql/ci/queueing_history_spec.rb"
    # rubocop:enable Layout/LineLength

    # rubocop:disable Gitlab/Json -- standard JSON is sufficient
    def self.run(rspec_args: nil, filter_tests_file: nil)
      new(rspec_args: rspec_args, filter_tests_file: filter_tests_file).run
    end

    def initialize(filter_tests_file: nil, rspec_args: nil)
      @filter_tests_file = filter_tests_file
      @rspec_args = rspec_args&.split(' ') || []
    end

    def run
      if ENV['GITLAB_CI'] && ENV['KNAPSACK_RSPEC_SUITE_REPORT_PATH']
        expected_duration_report = parse_expected_duration_from_master_report
        knapsack_dir = File.dirname(ENV['KNAPSACK_RSPEC_SUITE_REPORT_PATH'])
        FileUtils.mkdir_p(knapsack_dir)
        File.write(File.join(knapsack_dir, 'node_specs_expected_duration.json'), JSON.dump(expected_duration_report))

        Knapsack.logger.info "Expected duration for tests:\n\n"
        Knapsack.logger.info "#{JSON.pretty_generate(expected_duration_report)}\n\n"
      end

      if node_tests.empty?
        Knapsack.logger.info 'No tests to run on this node, exiting.'
        return
      end

      Knapsack.logger.info "Running command: #{rspec_command.join(' ')}"

      exec(*rspec_command)
    end

    private

    attr_reader :filter_tests_file, :rspec_args

    def parse_expected_duration_from_master_report
      master_report = JSON.parse(File.read(ENV['KNAPSACK_RSPEC_SUITE_REPORT_PATH']))
      return unless master_report

      Knapsack.logger.info "Parsing expected rspec suite duration..."
      duration_total = 0

      expected_duration_report = {}

      node_tests.each do |file|
        if master_report[file]
          duration_total += master_report[file]
          expected_duration_report[file] = master_report[file]
        else
          Knapsack.logger.info "#{file} not found in master report"
        end
      end

      Knapsack.logger.info "RSpec suite is expected to take #{readable_duration(duration_total)}."

      expected_duration_report
    end

    def rspec_command
      %w[bundle exec rspec].tap do |cmd|
        cmd.push(*rspec_args)
        cmd.push('--')
        # cmd.push(*node_tests)
        cmd.push(*TEST_FILES.split(' '))
      end
    end

    def node_tests
      allocator.node_tests
    end

    def filter_tests
      @filter_tests ||=
        filter_tests_file ? tests_from_file(filter_tests_file) : []
    end

    def tests_from_file(filter_tests_file)
      return [] unless File.exist?(filter_tests_file)

      File.read(filter_tests_file).split(' ')
    end

    def allocator
      @allocator ||=
        Knapsack::AllocatorBuilder.new(Knapsack::Adapters::RSpecAdapter).tap do |builder|
          builder.filter_tests = filter_tests
        end.allocator
    end
    # rubocop:enable Gitlab/Json
  end
end
# rubocop:enable Lint/Syntax
