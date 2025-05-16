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
    TEST_FILES = "ee/spec/controllers/projects/merge_requests_controller_spec.rb ee/spec/requests/search_controller_spec.rb
ee/spec/requests/api/merge_trains_spec.rb ee/spec/controllers/projects/issues_controller_spec.rb ee/spec/requests/api/protected_branches_spec.rb
ee/spec/requests/api/integrations_spec.rb ee/spec/requests/api/graphql/mutations/epic_tree/reorder_spec.rb ee/spec/controllers/groups/push_rules_controller_spec.rb
ee/spec/requests/api/graphql/mutations/work_items/create_spec.rb ee/spec/controllers/projects/security/vulnerabilities_controller_spec.rb ee/spec/controllers/groups/contribution_analytics_controller_spec.rb
ee/spec/controllers/groups/analytics/cycle_analytics/stages_controller_spec.rb ee/spec/requests/api/epic_links_spec.rb ee/spec/controllers/groups/epics/notes_controller_spec.rb ee/spec/requests/api/epic_issues_spec.rb
ee/spec/requests/api/graphql/secrets_management/project_secret_create_spec.rb ee/spec/controllers/repositories/git_http_controller_spec.rb ee/spec/requests/api/graphql/mutations/audit_events/external_audit_event_destinations/update_spec.rb
ee/spec/requests/api/graphql/gitlab_subscriptions/user_add_on_assignments/create_spec.rb ee/spec/requests/api/graphql/vulnerabilities/vulnerability_spec.rb ee/spec/requests/api/admin/search/zoekt_spec.rb
ee/spec/requests/api/graphql/mutations/compliance_management/compliance_framework/compliance_requirements/update_spec.rb ee/spec/requests/api/license_spec.rb ee/spec/requests/custom_roles/manage_merge_request_settings/request_spec.rb
ee/spec/requests/api/boards_spec.rb ee/spec/controllers/projects/integrations/jira/issues_controller_spec.rb ee/spec/requests/ee/projects/environments_controller_spec.rb
ee/spec/controllers/ee/projects/blob_controller_spec.rb ee/spec/controllers/projects/settings/repository_controller_spec.rb ee/spec/requests/groups/virtual_registries/maven/registries_controller_spec.rb
ee/spec/requests/api/resource_iteration_events_spec.rb ee/spec/requests/admin/users_controller_spec.rb ee/spec/requests/api/graphql/audit_events/streaming/http/namespace_filters/create_spec.rb ee/spec/requests/api/graphql/vulnerabilities/location_spec.rb
ee/spec/requests/api/graphql/project/dast_profiles_spec.rb ee/spec/controllers/admin/geo/settings_controller_spec.rb ee/spec/requests/admin/application_settings_controller_spec.rb ee/spec/requests/api/virtual_registries/packages/maven/endpoints_spec.rb
ee/spec/requests/api/graphql/mutations/security/configuration/set_container_scanning_for_registry_spec.rb ee/spec/requests/gitlab_subscriptions/api/internal/namespaces/provision_spec.rb
ee/spec/requests/api/graphql/remote_development/current_user/workspaces/with_no_args_spec.rb ee/spec/requests/api/graphql/gitlab_subscriptions/user_add_on_assignments/remove_spec.rb
ee/spec/controllers/projects/project_members_controller_spec.rb ee/spec/requests/api/graphql/merge_requests/policy_violations_spec.rb ee/spec/requests/api/graphql/remote_development/workspaces/with_project_ids_arg_spec.rb
ee/spec/requests/gitlab_subscriptions/trials/duo_pro_controller_spec.rb ee/spec/controllers/groups/analytics/cycle_analytics_controller_spec.rb ee/spec/requests/ee/groups/autocomplete_sources_spec.rb
ee/spec/requests/api/graphql/mutations/issues/set_epic_spec.rb ee/spec/requests/groups/usage_quotas_spec.rb ee/spec/requests/api/graphql/mutations/compliance_management/frameworks/update_spec.rb
ee/spec/requests/groups/two_factor_auths_controller_spec.rb ee/spec/requests/admin/application_settings/roles_and_permissions_controller_spec.rb ee/spec/requests/projects/security/dast_profiles_controller_spec.rb
ee/spec/requests/api/graphql/mutations/boards/issues/issue_move_list_spec.rb ee/spec/controllers/projects/integrations/zentao/issues_controller_spec.rb ee/spec/requests/api/graphql/mutations/compliance_management/frameworks/create_spec.rb
ee/spec/requests/api/ci/minutes_spec.rb ee/spec/requests/api/graphql/incident_management/issuable_resource_links_spec.rb ee/spec/requests/api/graphql/remote_development/workspaces/with_no_args_spec.rb ee/spec/requests/custom_roles/read_runners/request_spec.rb
ee/spec/controllers/projects/imports_controller_spec.rb ee/spec/requests/groups/saml_providers_controller_spec.rb ee/spec/requests/projects/settings/repository_controller_spec.rb ee/spec/requests/api/graphql/project/pipeline/security_report_finding_spec.rb
ee/spec/controllers/groups/roadmap_controller_spec.rb ee/spec/requests/custom_roles/admin_cicd_variables/groups_request_spec.rb ee/spec/requests/ee/projects/cycle_analytics_controller_spec.rb ee/spec/requests/api/statistics_spec.rb
ee/spec/requests/api/graphql/mutations/member_roles/update_spec.rb ee/spec/requests/api/graphql/mutations/users/member_roles/assign_spec.rb ee/spec/requests/projects/issue_feature_flags_controller_spec.rb ee/spec/requests/api/resource_weight_events_spec.rb
ee/spec/requests/api/graphql/mutations/dast_scanner_profiles/delete_spec.rb ee/spec/controllers/registrations/company_controller_spec.rb ee/spec/controllers/ee/projects/autocomplete_sources_controller_spec.rb
ee/spec/requests/api/graphql/mutations/audit_events/instance/amazon_s3_configurations/create_spec.rb ee/spec/requests/api/graphql/mutations/security/training_provider_update_spec.rb ee/spec/requests/api/graphql/mutations/member_roles/admin/delete_spec.rb
ee/spec/controllers/groups/todos_controller_spec.rb ee/spec/requests/admin/gitlab_duo/seat_utilization_controller_spec.rb ee/spec/requests/api/graphql/mutations/boards/lists/update_limit_metrics_spec.rb ee/spec/controllers/ee/projects/merge_requests/content_controller_spec.rb
ee/spec/requests/custom_roles/admin_compliance_framework/request_spec.rb ee/spec/requests/api/graphql/mutations/vulnerabilities/destroy_external_issue_link_spec.rb ee/spec/requests/api/graphql/ai/duo_settings/duo_settings_spec.rb
ee/spec/requests/api/graphql/vulnerabilities/severity_override_spec.rb ee/spec/requests/ee/api/graphql/merge_requests_query_spec.rb ee/spec/controllers/groups/analytics/repository_analytics_controller_spec.rb ee/spec/requests/api/snippets_spec.rb
ee/spec/requests/api/graphql/project/security_training_urls_spec.rb ee/spec/requests/groups/settings/remote_development/workspaces_controller_spec.rb ee/spec/controllers/groups/security/compliance_dashboards_controller_spec.rb ee/spec/requests/groups/add_ons/discover_duo_enterprise_controller_spec.rb
ee/spec/requests/groups/security/compliance_dashboard/frameworks_controller_spec.rb ee/spec/requests/api/graphql/project/push_rules_spec.rb ee/spec/requests/api/graphql/mutations/boards/update_epic_user_preferences_spec.rb ee/spec/requests/api/graphql/mutations/environments/canary_ingress/update_spec.rb
ee/spec/requests/api/graphql/project/vulnerability_archives_spec.rb ee/spec/requests/gitlab_subscriptions/api/internal/users_spec.rb ee/spec/requests/ide_controller_spec.rb ee/spec/requests/api/graphql/ai/agents/update_spec.rb ee/spec/requests/api/user_runners_spec.rb ee/spec/requests/ee/omniauth_callbacks_controller_spec.rb
ee/spec/requests/api/graphql/mutations/issuables/custom_fields/unarchive_spec.rb ee/spec/requests/api/graphql/audit_events/instance/amazon_s3_configuration_spec.rb ee/spec/controllers/ee/groups/settings/ci_cd_controller_spec.rb ee/spec/requests/groups/security/compliance_framework_reports_controller_spec.rb
ee/spec/mailers/devise_mailer_spec.rb ee/spec/requests/api/npm_project_packages_spec.rb ee/spec/requests/groups/security/inventory_controller_spec.rb ee/spec/requests/api/graphql/groups/saved_replies/create_spec.rb ee/spec/controllers/passwords_controller_spec.rb ee/spec/requests/admin/ai/duo_self_hosted_controller_spec.rb
ee/spec/requests/api/graphql/mutations/ai/delete_conversation_thread_spec.rb ee/spec/requests/omniauth_kerberos_spec.rb ee/spec/requests/anti_abuse/arkose_controller_spec.rb ee/spec/controllers/concerns/ee/preferred_language_switcher_spec.rb ee/spec/requests/custom_roles/read_admin_subscription/request_spec.rb
ee/spec/requests/admin/impersonation_tokens_controller_spec.rb ee/spec/requests/gitlab_subscriptions/api/internal/helpers_spec.rb ee/spec/requests/api/graphql/ci/runner_usage_by_project_spec.rb"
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
