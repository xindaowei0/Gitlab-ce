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

    # rubocop:disable Layout/LineLength -- This ia testing commit and will not be merged
    TEST_FILES = "spec/models/project_spec.rb spec/lib/gitlab/import_export/project/tree_saver_spec.rb spec/lib/gitlab/email/handler/create_note_handler_spec.rb spec/lib/gitlab/database/transaction/observer_spec.rb spec/models/container_repository_spec.rb spec/services/ci/job_artifacts/destroy_all_expired_service_spec.rb spec/lib/gitlab/ci/pipeline/chain/validate/abilities_spec.rb spec/lib/gitlab/background_migration/split_microsoft_applications_table_spec.rb spec/models/integrations/slack_spec.rb spec/policies/commit_policy_spec.rb spec/lib/gitlab/import_export/project/sample/relation_tree_restorer_spec.rb spec/models/concerns/deprecated_assignee_spec.rb spec/lib/gitlab/ci/status/stage/factory_spec.rb spec/lib/gitlab/background_migration/backfill_vs_code_settings_settings_context_hash_spec.rb spec/finders/ci/pipelines_for_merge_request_finder_spec.rb spec/lib/bulk_imports/common/pipelines/members_pipeline_spec.rb spec/lib/gitlab/blob_helper_spec.rb spec/lib/banzai/filter/issuable_reference_expansion_filter_spec.rb spec/graphql/mutations/design_management/delete_spec.rb spec/lib/gitlab/metrics/rails_slis_spec.rb spec/finders/ci/pipeline_schedules_finder_spec.rb spec/lib/gitlab/background_migration/delete_orphaned_groups_spec.rb spec/models/issue/metrics_spec.rb spec/lib/gitlab/database/dynamic_model_helpers_spec.rb spec/tasks/cache_rake_spec.rb spec/policies/protected_branch_policy_spec.rb spec/tasks/gitlab/ci_secure_files/migrate_rake_spec.rb spec/lib/gitlab/email/receiver_spec.rb spec/services/merge_requests/update_merge_schedule_service_spec.rb spec/models/clusters/kubernetes_namespace_spec.rb spec/services/commits/cherry_pick_service_spec.rb spec/serializers/merge_request_metrics_helper_spec.rb spec/services/branches/delete_service_spec.rb spec/lib/gitlab/background_migration/delete_orphaned_ci_runner_machine_records_on_self_managed_spec.rb spec/services/error_tracking/issue_update_service_spec.rb spec/services/milestones/closed_issues_count_service_spec.rb spec/lib/gitlab/data_builder/build_spec.rb spec/workers/projects/git_garbage_collect_worker_spec.rb spec/lib/gitlab/data_builder/issuable_spec.rb spec/models/fork_network_member_spec.rb spec/services/boards/issues/create_service_spec.rb spec/models/integrations/chat_message/alert_message_spec.rb spec/lib/gitlab/git/keep_around_spec.rb spec/lib/banzai/filter/references/alert_reference_filter_spec.rb spec/presenters/issue_presenter_spec.rb spec/services/projects/move_notification_settings_service_spec.rb spec/uploaders/file_mover_spec.rb spec/workers/stuck_export_jobs_worker_spec.rb spec/lib/gitlab/ci/status/build/failed_allowed_spec.rb spec/workers/container_expiration_policy_worker_spec.rb spec/workers/issue_due_scheduler_worker_spec.rb spec/services/jira_connect_installations/update_service_spec.rb spec/lib/gitlab/graphs/commits_spec.rb spec/services/packages/cleanup/update_policy_service_spec.rb spec/services/database/consistency_fix_service_spec.rb spec/lib/banzai/filter/autolink_filter_spec.rb spec/lib/atlassian/jira_connect/serializers/repository_entity_spec.rb spec/services/packages/mark_package_for_destruction_service_spec.rb spec/graphql/mutations/releases/delete_spec.rb spec/services/clusters/agents/authorize_proxy_user_service_spec.rb spec/lib/gitlab/gitaly_client/repository_service_spec.rb spec/workers/members/expiring_worker_spec.rb spec/models/concerns/cron_schedulable_spec.rb spec/lib/gitlab/github_import/importer/pull_requests/merged_by_importer_spec.rb spec/models/bulk_imports/export_batch_spec.rb spec/graphql/resolvers/ci/runner_projects_resolver_spec.rb spec/services/terraform/states/trigger_destroy_service_spec.rb spec/finders/merge_request/metrics_finder_spec.rb spec/lib/api/entities/hook_spec.rb spec/lib/api/helpers/members_helpers_spec.rb spec/models/achievements/achievement_spec.rb spec/services/projects/all_merge_requests_count_service_spec.rb spec/lib/gitlab/quick_actions/extractor_spec.rb spec/lib/gitlab/database/postgres_partition_spec.rb spec/graphql/resolvers/user_discussions_count_resolver_spec.rb spec/lib/gitlab/auth/editor_extensions/language_server_client_verifier_spec.rb spec/workers/gitlab/bitbucket_import/import_pull_request_notes_worker_spec.rb spec/graphql/mutations/environments/create_spec.rb spec/serializers/merge_request_sidebar_basic_entity_spec.rb spec/policies/terraform/state_policy_spec.rb spec/lib/gitlab/database/query_analyzers/restrict_allowed_schemas_spec.rb spec/lib/gitlab/database/partitioning_migration_helpers/backfill_partitioned_table_spec.rb spec/serializers/fork_namespace_entity_spec.rb spec/views/projects/project_members/index.html.haml_spec.rb spec/lib/gitlab/repositories/identifier_spec.rb spec/graphql/types/ml/candidate_type_spec.rb spec/finders/organizations/groups_finder_spec.rb spec/lib/gitlab/ci/pipeline/quota/size_spec.rb spec/graphql/resolvers/namespaces/work_items_resolver_spec.rb spec/services/environments/reset_auto_stop_service_spec.rb spec/lib/gitlab/bitbucket_import/importers/lfs_object_importer_spec.rb spec/services/ci/pipelines/clear_persistent_ref_service_spec.rb spec/lib/gitlab/database/migrations/instrumentation_spec.rb spec/rubocop/cop/migration/prevent_index_creation_spec.rb spec/lib/gitlab/issuables_count_for_state_spec.rb spec/models/concerns/partitioned_table_spec.rb spec/lib/gitlab/diff/parallel_diff_spec.rb spec/serializers/feature_flag_entity_spec.rb spec/rubocop/cop/gitlab/feature_flag_key_dynamic_spec.rb spec/services/merge_requests/mergeability/check_conflict_status_service_spec.rb spec/lib/gitlab/ci/config/entry/artifacts_spec.rb spec/lib/gitlab/bitbucket_import/project_creator_spec.rb spec/models/clusters/agents/authorizations/ci_access/group_authorization_spec.rb spec/lib/sidebars/user_profile/menus/followers_menu_spec.rb spec/lib/api/entities/diff_spec.rb spec/lib/system_check/simple_executor_spec.rb spec/lib/gitlab/sidekiq_daemon/monitor_spec.rb spec/lib/gitlab/auth/external_username_sanitizer_spec.rb spec/lib/gitlab/template_parser/parser_spec.rb spec/services/pages/domains/retry_acme_order_service_spec.rb spec/lib/security/ci_configuration/sast_build_action_spec.rb spec/workers/gitlab/github_import/import_issue_worker_spec.rb spec/graphql/resolvers/projects/grafana_integration_resolver_spec.rb spec/models/clusters/agents/authorizations/ci_access/implicit_authorization_spec.rb spec/lib/gitlab/daemon_spec.rb spec/lib/gitlab/endpoint_attributes_spec.rb spec/components/pajamas/radio_tag_component_spec.rb spec/helpers/form_helper_spec.rb spec/presenters/ml/candidate_presenter_spec.rb spec/lib/gitlab/safe_request_loader_spec.rb spec/lib/gitlab/import/errors_spec.rb spec/lib/grafana/time_window_spec.rb spec/db/avoid_migration_name_collisions_spec.rb spec/lib/gitlab/sidekiq_middleware/concurrency_limit/workers_map_spec.rb spec/lib/gitlab/sidekiq_middleware/concurrency_limit/concurrency_limit_service_spec.rb spec/rubocop/cop/migration/schedule_async_spec.rb spec/lib/gitlab/ci/config/yaml/loader_spec.rb spec/lib/gitlab/database_importers/work_items/related_links_restrictions_importer_spec.rb spec/graphql/types/commit_signature_interface_spec.rb spec/views/projects/pages_domains/_form.html.haml_spec.rb spec/lib/system_check/app/git_user_default_ssh_config_check_spec.rb spec/lib/api/entities/bulk_imports/export_batch_status_spec.rb spec/models/concerns/x509_serial_number_attribute_spec.rb spec/tooling/danger/master_pipeline_status_spec.rb spec/models/shard_spec.rb spec/lib/gitlab/git/changes_spec.rb spec/lib/gitlab/shard_health_cache_spec.rb spec/lib/gitlab/tracking/service_ping_context_spec.rb spec/tooling/lib/tooling/find_files_using_feature_flags_spec.rb spec/lib/web_ide/settings_sync_spec.rb spec/models/concerns/safe_url_spec.rb spec/lib/sidebars/projects/menus/external_issue_tracker_menu_spec.rb spec/validators/sha_validator_spec.rb spec/finders/achievements/achievements_finder_spec.rb spec/lib/gitlab/usage_data_counters/merge_request_widget_extension_counter_spec.rb spec/initializers/diagnostic_reports_spec.rb spec/lib/gitlab/doorkeeper_secret_storing/secret/pbkdf2_sha512_spec.rb spec/lib/gitlab/safe_request_purger_spec.rb spec/graphql/types/work_items/widgets/error_tracking_status_enum_spec.rb spec/graphql/resolvers/audit_events/audit_event_definitions_resolver_spec.rb spec/graphql/types/packages/cleanup/policy_type_spec.rb spec/lib/gitlab/polling_interval_spec.rb spec/lib/gitlab/instrumentation/rate_limiting_gates_spec.rb spec/serializers/import/fogbugz_provider_repo_entity_spec.rb spec/helpers/url_helper_spec.rb spec/workers/gitlab/github_import/pull_requests/import_merged_by_worker_spec.rb spec/lib/gitlab/console_spec.rb spec/helpers/components_helper_spec.rb spec/models/authn/personal_access_token_last_used_ip_spec.rb spec/graphql/types/import/source_user_type_spec.rb spec/lib/gitlab/database/schema_migrations/migrations_spec.rb spec/lib/gitlab/internal_events/events_router_spec.rb spec/lib/gitlab/database/migrations/observers/query_details_spec.rb spec/graphql/types/projects/topic_type_spec.rb spec/rubocop/cop/migration/avoid_finalize_background_migration_spec.rb spec/services/packages/nuget/metadata_extraction_service_spec.rb spec/lib/gitlab/usage/metrics/instrumentations/cert_based_clusters_ff_metric_spec.rb spec/lib/gitlab/ci/pipeline/metrics_spec.rb spec/graphql/types/users/email_type_spec.rb spec/lib/gitlab/grape_logging/formatters/lograge_with_timestamp_spec.rb spec/lib/gitlab/usage/metrics/instrumentations/prometheus_metrics_enabled_metric_spec.rb spec/graphql/types/ci_configuration/sast/ui_component_size_enum_spec.rb spec/graphql/types/work_items/widgets/linked_items_create_input_type_spec.rb spec/graphql/types/alert_management/domain_filter_enum_spec.rb spec/helpers/admin/jobs_helper_spec.rb spec/services/bulk_imports/get_importable_data_service_spec.rb spec/lib/gitlab/ci/reports/sbom/reports_spec.rb spec/lib/gitlab/quick_actions/dsl_spec.rb spec/lib/web_ide/settings_spec.rb spec/graphql/types/packages/protection/rule_access_level_enum_spec.rb spec/graphql/types/permission_types/ci/pipeline_schedule_type_spec.rb spec/graphql/types/permission_types/members/group_member_spec.rb spec/dot_gitlab_ci/ci_configuration_validation/merge_request_pipeline_spec.rb spec/lib/gitlab/background_migration/backfill_dast_site_profile_secret_variables_project_id_spec.rb spec/lib/gitlab/background_migration/backfill_operations_strategies_user_lists_project_id_spec.rb spec/lib/gitlab/background_migration/backfill_vulnerability_merge_request_links_project_id_spec.rb"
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
