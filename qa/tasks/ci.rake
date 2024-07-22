# frozen_string_literal: true

namespace :ci do
  require_relative "helpers/util"

  include Task::Helpers::Util

  desc "Detect changes and populate test variables for selective test execution and feature flag testing"
  task :detect_changes, [:env_file] do |_, args|
    env_file = args[:env_file]
    abort("ERROR: Path for environment file must be provided") unless env_file

    diff = mr_diff
    labels = mr_labels
    # Assign mapping of groups to tests in stages other than the groups defined stage
    additional_group_spec_list = { 'gitaly' => %w[create] }

    qa_changes = QA::Tools::Ci::QaChanges.new(diff, labels, additional_group_spec_list)
    logger = qa_changes.logger

    logger.info("Analyzing merge request changes")
    # skip running tests when only quarantine changes detected
    if qa_changes.quarantine_changes?
      logger.info(" merge request contains only quarantine changes, e2e test execution will be skipped!")
      append_to_file(env_file, "QA_SKIP_ALL_TESTS=true")
      next
    end

    run_all_label_present = mr_labels.include?("pipeline:run-all-e2e")
    run_no_tests_label_present = mr_labels.include?("pipeline:skip-e2e")

    if run_all_label_present && run_no_tests_label_present
      raise 'cannot have both pipeline:run-all-e2e and pipeline:skip-e2e labels. Please remove one of these labels'
    end

    if run_no_tests_label_present
      logger.info(" merge request has pipeline:skip-e2e label, e2e test execution will be skipped.")
      append_to_file(env_file, "QA_SKIP_ALL_TESTS=true")
    end

    # on run-all label of framework changes do not infer specific tests
    # tests = run_all_label_present || qa_changes.framework_changes? ? nil : qa_changes.qa_tests
    tests = "qa/specs/features/browser_ui/3_create/repository/protected_tags_spec.rb
qa/specs/features/browser_ui/2_plan/issue/collapse_comments_in_discussions_spec.rb
qa/specs/features/browser_ui/3_create/merge_request/create_merge_request_spec.rb
qa/specs/features/ee/browser_ui/2_plan/insights/default_insights_spec.rb
qa/specs/features/browser_ui/5_package/container_registry/saas/pull_container_registry_image_spec.rb
qa/specs/features/browser_ui/10_govern/login/2fa_recovery_spec.rb
qa/specs/features/browser_ui/3_create/snippet/clone_push_pull_project_snippet_spec.rb
qa/specs/features/ee/browser_ui/3_create/repository/code_owners_spec.rb
qa/specs/features/browser_ui/3_create/repository/clone_spec.rb
qa/specs/features/browser_ui/6_release/deploy_key/clone_using_deploy_key_spec.rb
qa/specs/features/browser_ui/4_verify/ci_job_artifacts/job_artifacts_access_keyword_spec.rb
qa/specs/features/api/3_create/repository/commit_to_templated_project_spec.rb
qa/specs/features/browser_ui/4_verify/pipeline/include_multiple_files_from_a_project_spec.rb
qa/specs/features/browser_ui/3_create/repository/push_over_ssh_spec.rb
qa/specs/features/ee/browser_ui/10_govern/dismissed_vulnerabilities_in_security_widget_spec.rb
qa/specs/features/browser_ui/5_package/package_registry/conan_repository_spec.rb
qa/specs/features/ee/browser_ui/10_govern/vulnerability_management_spec.rb
qa/specs/features/browser_ui/3_create/web_ide/add_new_directory_in_web_ide_spec.rb
qa/specs/features/ee/browser_ui/10_govern/group/group_audit_event_streaming_spec.rb"
    # When QA_TESTS only contain folders and no specific specs, populate KNAPSACK_TEST_FILE_PATTERN
    if tests && tests.split(' ').none? { |item| item.include?('_spec') }
      test_paths = tests.split(' ').map { |item| "#{item}**/*" }

      files_pattern = "{#{test_paths.join(',')}}"

      logger.info(" Files pattern for tests: #{files_pattern}")
      append_to_file(env_file, <<~TXT)
        KNAPSACK_TEST_FILE_PATTERN='#{files_pattern}'
      TXT
    end

    # When number of QA_TESTS is greater than 25
    if tests && tests.split(' ').size > 25
      files_pattern = "{#{tests.split(' ').join(',')}}"
      append_to_file(env_file, <<~TXT)
        KNAPSACK_TEST_FILE_PATTERN='#{files_pattern}'
      TXT
    end

    if run_all_label_present
      logger.info(" merge request has pipeline:run-all-e2e label, full test suite will be executed")
      append_to_file(env_file, "QA_RUN_ALL_E2E_LABEL=true\n")
    elsif qa_changes.framework_changes? # run all tests when framework changes detected
      logger.info(" merge request contains qa framework changes, full test suite will be executed")
      append_to_file(env_file, "QA_FRAMEWORK_CHANGES=true\n")
    elsif tests
      logger.info(" detected following specs to execute: '#{tests}'")
    else
      logger.info(" no specific specs to execute detected")
    end

    # always check all test suites in case a suite is defined but doesn't have any runnable specs
    suites = QA::Tools::Ci::NonEmptySuites.new(tests).fetch
    append_to_file(env_file, <<~TXT)
      QA_SUITES='#{suites}'
      QA_TESTS='#{tests}'
    TXT

    # check if mr contains feature flag changes
    feature_flags = QA::Tools::Ci::FfChanges.new(diff).fetch
    append_to_file(env_file, "QA_FEATURE_FLAGS='#{feature_flags}'")
  end

  desc "Export test run metrics to influxdb"
  task :export_test_metrics, [:glob] do |_, args|
    raise("Metrics file glob pattern is required") unless args[:glob]

    QA::Tools::Ci::TestMetrics.export(args[:glob])
  end

  desc "Export code paths mapping to GCP"
  task :export_code_paths_mapping, [:glob] do |_, args|
    raise("Code paths mapping JSON glob pattern is required") unless args[:glob]

    QA::Tools::Ci::ExportCodePathsMapping.export(args[:glob])
  end
end
