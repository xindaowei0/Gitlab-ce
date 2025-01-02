# frozen_string_literal: true

namespace :ci do
  desc "Detect changes and populate test variables for selective test execution and feature flag testing"
  task :generate_e2e_pipelines, [:pipeline_path] do |_, args|
    require_relative "helpers/util"

    include Task::Helpers::Util
    include QA::Tools::Ci::Helpers

    pipeline_path = args[:pipeline_path] || "tmp"
    diff = mr_diff
    labels = mr_labels
    run_all_label_present = mr_labels.include?("pipeline:run-all-e2e")
    run_no_tests_label_present = mr_labels.include?("pipeline:skip-e2e")

    logger.info("Analyzing merge request changes")
    qa_changes = QA::Tools::Ci::QaChanges.new(diff, labels, additional_group_spec_list)

    # skip running tests when only quarantine changes detected or skip-e2e label is present
    if qa_changes.quarantine_changes?
      logger.info(" merge request contains only quarantine changes, e2e test execution will be skipped!")
      QA::Tools::Ci::PipelineCreator.create_noop(pipeline_path: pipeline_path, logger: logger)
      next
    elsif run_no_tests_label_present
      logger.info(" merge request has pipeline:skip-e2e label, e2e test execution will be skipped.")
      QA::Tools::Ci::PipelineCreator.create_noop(pipeline_path: pipeline_path, logger: logger)
      next
    end

    if run_all_label_present && run_no_tests_label_present
      raise 'cannot have both pipeline:run-all-e2e and pipeline:skip-e2e labels. Please remove one of these labels'
    end

    # on run-all label or framework changes do not infer specific tests
    tests = run_all_label_present || qa_changes.framework_changes? ? nil : qa_changes.qa_tests

    if run_all_label_present
      logger.info(" merge request has pipeline:run-all-e2e label, full test suite will be executed")
      append_to_file(env_file, "QA_RUN_ALL_E2E_LABEL=true\n")
    elsif qa_changes.framework_changes? # run all tests when framework changes detected
      logger.info(" merge request contains qa framework changes, full test suite will be executed")
      append_to_file(env_file, "QA_FRAMEWORK_CHANGES=true\n")
    elsif tests
      logger.info(" detected following specs to execute: '#{tests}'")
    else
      logger.info(" no specific specs to execute detected, running full test suites will be executed")
    end

    feature_flags = QA::Tools::Ci::FfChanges.new(diff).fetch

    QA::Tools::Ci::PipelineCreator.new(
      examples: tests&.split(" ") || [],
      pipeline_path: pipeline_path,
      logger: logger,
      env: { "QA_FEATURE_FLAGS" => feature_flags }
    ).create
  end

  desc "Export test run metrics to influxdb"
  task :export_test_metrics, [:glob] do |_, args|
    raise("Metrics file glob pattern is required") unless args[:glob]

    QA::Tools::Ci::TestMetrics.export(args[:glob])
  end

  desc "Export code paths mapping to GCP"
  task :export_code_paths_mapping, [:glob] do |_, args|
    raise("Code paths mapping JSON glob pattern is required") unless args[:glob]

    QA::Tools::Ci::CodePathsMapping.export(args[:glob])
  end
end
