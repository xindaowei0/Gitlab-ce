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
module Tooling
  class ParallelRSpecRunner
    include Tooling::Helpers::DurationFormatter

    TEST_FILES = "ee/spec/lib/gitlab/insights/finders/issuable_finder_spec.rb ee/spec/lib/ee/gitlab/usage_data_spec.rb ee/spec/models/ci/minutes/notification_spec.rb ee/spec/workers/product_analytics/sync_funnels_worker_spec.rb ee/spec/services/approval_rules/create_service_spec.rb ee/spec/workers/audit_events/audit_event_streaming_worker_spec.rb ee/spec/models/vulnerabilities/feedback_spec.rb ee/spec/lib/gitlab/analytics/cycle_analytics/summary/group/stage_summary_spec.rb ee/spec/models/approval_wrapped_rule_spec.rb ee/spec/lib/ee/gitlab/background_migration/backfill_has_vulnerability_resolution_spec.rb ee/spec/services/work_items/update_service_spec.rb ee/spec/workers/search/elastic/trigger_indexing_worker_spec.rb ee/spec/models/concerns/approver_migrate_hook_spec.rb ee/spec/services/epics/related_epic_links/destroy_service_spec.rb ee/spec/graphql/ee/resolvers/namespace_projects_resolver_spec.rb ee/spec/models/ee/project_group_link_spec.rb ee/spec/services/ai/amazon_q/amazon_q_trigger_service_spec.rb ee/spec/elastic/migrate/20241107144941_backfill_traversal_ids_on_merge_requests_spec.rb ee/spec/services/software_license_policies/create_service_spec.rb ee/spec/graphql/resolvers/vulnerabilities_resolver_spec.rb ee/spec/finders/ee/group_members_finder_spec.rb ee/spec/services/ee/branches/delete_service_spec.rb ee/spec/tasks/work_items/epics_spec.rb ee/spec/finders/snippets_finder_spec.rb ee/spec/services/ci/create_pipeline_service/compliance_spec.rb ee/spec/services/ee/issues/close_service_spec.rb ee/spec/policies/issue_policy_spec.rb ee/spec/services/ee/projects/autocomplete_service_spec.rb ee/spec/models/namespaces/free_user_cap/enforcement_spec.rb ee/spec/services/security/ingestion/tasks/ingest_identifiers_spec.rb ee/spec/services/geo/container_repository_sync_service_spec.rb ee/spec/lib/gitlab/llm/templates/vulnerabilities/resolve_vulnerability_spec.rb ee/spec/presenters/audit_event_presenter_spec.rb ee/spec/workers/secrets_management/provision_project_secrets_manager_worker_spec.rb ee/spec/lib/remote_development/workspace_operations/reconcile/persistence/workspaces_to_be_returned_finder_spec.rb ee/spec/presenters/subscription_presenter_spec.rb ee/spec/models/package_metadata/affected_package_spec.rb ee/spec/models/ee/description_version_spec.rb ee/spec/lib/remote_development/workspace_operations/reconcile/persistence/workspaces_to_be_returned_updater_spec.rb ee/spec/workers/incident_management/apply_incident_sla_exceeded_label_worker_spec.rb ee/spec/policies/vulnerabilities/merge_request_link_policy_spec.rb ee/spec/models/preloaders/environments/protected_environment_preloader_spec.rb ee/spec/helpers/security_helper_spec.rb ee/spec/lib/gitlab/usage/metrics/instrumentations/count_workspaces_metric_spec.rb ee/spec/graphql/mutations/security/ci_configuration/configure_dependency_scanning_spec.rb ee/spec/workers/search/zoekt/repo_to_index_event_worker_spec.rb ee/spec/helpers/ee/gitlab_routing_helper_spec.rb ee/spec/services/users_ops_dashboard_projects/destroy_service_spec.rb ee/spec/services/issues/duplicate_service_spec.rb ee/spec/models/work_items/progress_spec.rb ee/spec/policies/dast_scanner_profile_policy_spec.rb ee/spec/services/ee/event_create_service_spec.rb ee/spec/serializers/security/vulnerability_report_data_entity_spec.rb ee/spec/models/boards/epic_board_recent_visit_spec.rb ee/spec/graphql/resolvers/requirements_management/test_reports_resolver_spec.rb ee/spec/services/groups/ssh_certificates/find_service_spec.rb ee/spec/serializers/vulnerabilities/feedback_entity_spec.rb ee/spec/lib/search/elastic/references/embedding_spec.rb ee/spec/finders/dast/profiles_finder_spec.rb ee/spec/models/geo/secondary_usage_data_spec.rb ee/spec/services/clusters/agents/create_url_configuration_service_spec.rb ee/spec/serializers/ee/issue_entity_spec.rb ee/spec/graphql/resolvers/vulnerabilities/identifier_search_resolver_spec.rb ee/spec/helpers/ee/work_items_helper_spec.rb ee/spec/workers/users/unconfirmed_users_deletion_cron_worker_spec.rb ee/spec/workers/dependencies/export_worker_spec.rb ee/spec/services/gitlab_subscriptions/members/added_service_spec.rb ee/spec/lib/gitlab/llm/completions/generate_commit_message_spec.rb ee/spec/lib/ee/gitlab/application_context_spec.rb ee/spec/models/sbom/source_package_spec.rb ee/spec/lib/environments/protected_environment_authorization_rule_changes_auditor_spec.rb ee/spec/services/iterations/cadences/create_service_spec.rb ee/spec/presenters/project_clusterable_presenter_spec.rb ee/spec/workers/iterations/cadences/create_iterations_worker_spec.rb ee/spec/graphql/types/dast/pre_scan_verification_step_type_spec.rb ee/spec/services/ai/duo_workflows/create_checkpoint_service_spec.rb ee/spec/services/geo/node_status_request_service_spec.rb ee/spec/lib/system_check/geo/database_replication_working_check_spec.rb ee/spec/workers/iterations/cadences/schedule_create_iterations_worker_spec.rb ee/spec/services/users/email_verification/send_custom_confirmation_instructions_service_spec.rb ee/spec/workers/compliance_management/standards/gitlab/at_least_two_approvals_worker_spec.rb ee/spec/workers/merge_requests/remove_user_approval_rules_worker_spec.rb ee/spec/finders/geo_node_finder_spec.rb ee/spec/validators/remote_development/workspace_container_resources_validator_spec.rb ee/spec/lib/ee/gitlab/observability_spec.rb ee/spec/services/gitlab_subscriptions/user_add_on_assignments/saas/create_service_spec.rb ee/spec/lib/api/entities/pending_member_spec.rb ee/spec/serializers/vulnerabilities/identifier_entity_spec.rb ee/spec/models/geo/event_log_spec.rb ee/spec/models/concerns/elastic/projects_search_spec.rb ee/spec/services/geo/replication_toggle_request_service_spec.rb ee/spec/lib/ee/gitlab/application_rate_limiter_spec.rb ee/spec/services/analytics/devops_adoption/snapshots/update_service_spec.rb ee/spec/models/onboarding/invite_registration_spec.rb ee/spec/lib/gitlab/customers_dot/jwt_spec.rb ee/spec/lib/ai/context/dependencies/config_files/python_poetry_spec.rb ee/spec/models/approval_rules/approval_project_rules_group_spec.rb ee/spec/lib/search/zoekt/cache_spec.rb ee/spec/models/integrations/chat_message/vulnerability_message_spec.rb ee/spec/lib/bulk_imports/groups/graphql/get_iterations_query_spec.rb ee/spec/models/ai/ai_resource/epic_spec.rb ee/spec/lib/gitlab/llm/logger_spec.rb ee/spec/serializers/gitlab_subscriptions/member_management/member_approval_entity_spec.rb ee/spec/helpers/manual_quarterly_co_term_banner_helper_spec.rb ee/spec/models/concerns/strip_attribute_spec.rb ee/spec/services/personal_access_tokens/revoke_service_audit_log_spec.rb ee/spec/graphql/types/ci/runner_cloud_provisioning_type_spec.rb ee/spec/lib/gitlab/auth/group_saml/response_store_spec.rb ee/spec/services/emails/confirm_service_spec.rb ee/spec/graphql/types/projects/services_enum_spec.rb ee/spec/workers/geo/event_worker_spec.rb ee/spec/elastic/migrate/20231005103449_reindex_and_remove_leftover_merge_request_in_main_index_spec.rb ee/spec/graphql/types/gitlab_subscriptions/user_add_on_assignment_type_spec.rb ee/spec/lib/ee/gitlab/auth/ldap/config_spec.rb ee/spec/lib/ee/gitlab/template/gitlab_ci_yml_template_spec.rb ee/spec/lib/gitlab/usage/metrics/instrumentations/member_management_enabled_metric_spec.rb ee/spec/graphql/types/google_cloud/artifact_registry/docker_image_type_spec.rb ee/spec/lib/gitlab/llm/chain/tools/explain_vulnerability/prompts/anthropic_spec.rb ee/spec/graphql/types/projects/compliance_standards/project_adherence_input_type_spec.rb ee/spec/graphql/types/ai/feature_settings/providers_enum_spec.rb ee/spec/graphql/ee/types/deployment_type_spec.rb ee/spec/graphql/types/dast/scan_method_type_enum_spec.rb ee/spec/graphql/types/sbom/license_type_spec.rb ee/spec/graphql/types/vulnerability_details/file_location_type_spec.rb ee/spec/graphql/types/security_orchestration/vulnerability_management_policy_type_spec.rb ee/spec/graphql/types/security/finding_reports_comparer/finding_type_spec.rb"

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
