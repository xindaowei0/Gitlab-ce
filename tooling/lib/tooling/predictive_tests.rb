# frozen_string_literal: true

# rubocop:disable Gitlab/Json -- not in Rails environment

require_relative 'find_changes'
require_relative 'find_tests'
require_relative 'find_files_using_feature_flags'
require_relative 'mappings/graphql_base_type_mappings'
require_relative 'mappings/js_to_system_specs_mappings'
require_relative 'mappings/partial_to_views_mappings'
require_relative 'mappings/view_to_js_mappings'
require_relative 'mappings/view_to_system_specs_mappings'
require_relative 'events/track_pipeline_events'
require_relative 'helpers/file_handler'

module Tooling
  class PredictiveTests
    include Helpers::FileHandler

    REQUIRED_ENV_VARIABLES = %w[
      RSPEC_CHANGED_FILES_PATH
      RSPEC_MATCHING_TESTS_PATH
      RSPEC_VIEWS_INCLUDING_PARTIALS_PATH
      FRONTEND_FIXTURES_MAPPING_PATH
      RSPEC_MATCHING_JS_FILES_PATH
    ].freeze

    def initialize
      missing_env_variables = REQUIRED_ENV_VARIABLES.select { |key| ENV[key.to_s].to_s.empty? }
      unless missing_env_variables.empty?
        raise "[predictive tests] Missing ENV variable(s): #{missing_env_variables.join(',')}."
      end

      @rspec_changed_files_path            = ENV['RSPEC_CHANGED_FILES_PATH']
      @rspec_matching_tests_path           = ENV['RSPEC_MATCHING_TESTS_PATH']
      @rspec_views_including_partials_path = ENV['RSPEC_VIEWS_INCLUDING_PARTIALS_PATH']
      @frontend_fixtures_mapping_path      = ENV['FRONTEND_FIXTURES_MAPPING_PATH']
      @rspec_matching_js_files_path        = ENV['RSPEC_MATCHING_JS_FILES_PATH']
      @predictive_tests_strategy           = ENV['PREDICTIVE_TESTS_STRATEGY'] || 'described_class'

      @calculate_metrics = ENV['PREDICTIVE_TESTS_CALCULATE_METRICS'] == 'true'
      @predictive_tests_track_events = ENV['PREDICTIVE_TESTS_TRACK_EVENTS'] == 'true'
      @rspec_failed_tests_dir = ENV['RSPEC_FAILED_TESTS_DIR'] || 'tmp/latest_failed_tests'
      @rspec_failed_tests_file = File.join(@rspec_failed_tests_dir, 'rspec_all_failed_tests.txt')
      @crystalball_mapping_path = ENV['RSPEC_TESTS_MAPPING_PATH']
    end

    def execute
      execute_test_selection
      calculate_and_record_metrics if @calculate_metrics
    end

    def execute_test_selection
      Tooling::FindChanges.new(
        from: :api,
        changed_files_pathname: rspec_changed_files_path
      ).execute
      Tooling::FindFilesUsingFeatureFlags.new(changed_files_pathname: rspec_changed_files_path).execute
      Tooling::FindTests.new(rspec_changed_files_path, rspec_matching_tests_path).execute
      Tooling::Mappings::PartialToViewsMappings.new(
        rspec_changed_files_path, rspec_views_including_partials_path).execute
      Tooling::FindTests.new(rspec_views_including_partials_path, rspec_matching_tests_path).execute
      Tooling::Mappings::JsToSystemSpecsMappings.new(rspec_changed_files_path, rspec_matching_tests_path).execute
      Tooling::Mappings::GraphqlBaseTypeMappings.new(rspec_changed_files_path, rspec_matching_tests_path).execute
      Tooling::Mappings::ViewToSystemSpecsMappings.new(rspec_changed_files_path, rspec_matching_tests_path).execute
      Tooling::FindChanges.new(
        from: :changed_files,
        changed_files_pathname: rspec_changed_files_path,
        predictive_tests_pathname: rspec_matching_tests_path,
        frontend_fixtures_mapping_pathname: frontend_fixtures_mapping_path
      ).execute
      Tooling::Mappings::ViewToJsMappings.new(rspec_changed_files_path, rspec_matching_js_files_path).execute
    end

    private

    attr_reader :rspec_changed_files_path,
      :rspec_matching_tests_path,
      :rspec_views_including_partials_path,
      :frontend_fixtures_mapping_path,
      :rspec_matching_js_files_path,
      :predictive_tests_strategy,
      :calculate_metrics,
      :rspec_failed_tests_file,
      :crystalball_mapping_path

    def calculate_and_record_metrics
      puts "[predictive tests] Calculating metrics..."

      changed_files = read_array_from_file(rspec_changed_files_path)
      # based on the predictive test selection strategy
      predicted_tests = read_array_from_file(rspec_matching_tests_path)
      # actual failed test from Tier-3 run
      failed_tests = read_array_from_file(rspec_failed_tests_file)
      crystalball_mapping = load_crystalball_mapping

      metrics = calculate_metrics_data(changed_files, predicted_tests, failed_tests, crystalball_mapping)

      save_metrics(metrics)
      track_metrics_events(metrics) if @predictive_tests_track_events

      puts "[predictive tests] Metrics calculation completed"

    rescue StandardError => e
      puts "[predictive tests] Warning: Metrics calculation failed: #{e.message}"
      puts e.backtrace.first(5) if e.backtrace
    end

    def load_crystalball_mapping
      return {} unless crystalball_mapping_path && File.exist?(crystalball_mapping_path)

      JSON.parse(File.read(crystalball_mapping_path))
    rescue JSON::ParserError, StandardError
      {}
    end

    def calculate_metrics_data(changed_files, predicted_tests, failed_tests, crystalball_mapping)
      predicted_tests_set = predicted_tests.to_set
      failed_set = failed_tests.to_set

      # Core metrics
      correctly_predicted_failing = (predicted_tests_set & failed_set).size
      missed_failing = (failed_set - predicted_tests_set).size

      # Crystalball analysis
      tests_selected_by_crystalball = get_tests_selected_by_crystalball(changed_files, crystalball_mapping)
      all_tests_in_mapping = get_all_tests_from_mapping(crystalball_mapping)
      changed_files_in_mapping = count_changed_files_in_mapping(changed_files, crystalball_mapping)

      {
        timestamp: Time.now.iso8601,
        strategy: predictive_tests_strategy,
        core_metrics: {
          changed_files_count: changed_files.size,
          predicted_tests_count: predicted_tests.size,
          failed_tests_count: failed_tests.size,
          correctly_predicted_failing_tests: correctly_predicted_failing,
          missed_failing_tests: missed_failing,
          test_selection_accuracy: safe_divide(correctly_predicted_failing, failed_tests.size, 1.0),
          failure_miss_rate: safe_divide(missed_failing, failed_tests.size),
          changed_files_mapped_ratio: safe_divide(changed_files_in_mapping, changed_files.size, 1.0)
        },
        mapping_metrics: {
          total_tests_in_mapping: all_tests_in_mapping.size,
          tests_selected_by_crystalball: tests_selected_by_crystalball.size,
          # Ratio of tests that are selected by crystalball against all tests
          # predicted by predictive selection strategy (including static mappings)
          crystalball_test_selection_ratio: safe_divide(tests_selected_by_crystalball.size, predicted_tests.size),
          failed_tests_in_mapping: (failed_set & all_tests_in_mapping).size,
          failed_tests_mapped_ratio: safe_divide((failed_set & all_tests_in_mapping).size, failed_tests.size, 1.0)
        }
      }
    end

    def safe_divide(numerator, denominator, default = 0.0)
      return default if denominator == 0

      (numerator.to_f / denominator).round(4)
    end

    def get_tests_selected_by_crystalball(changed_files, crystalball_mapping)
      changed_files
        .filter_map { |file| crystalball_mapping[file] }
        .flatten
        .to_set
    end

    def get_all_tests_from_mapping(crystalball_mapping)
      crystalball_mapping.values.flatten.to_set
    end

    def count_changed_files_in_mapping(changed_files, crystalball_mapping)
      changed_files.count { |file| crystalball_mapping[file]&.any? }
    end

    def save_metrics(metrics)
      output_path = ENV['PREDICTIVE_TESTS_METRICS_PATH'] || 'tmp/predictive_test_metrics.json'
      File.write(output_path, JSON.pretty_generate(metrics))
    end

    def track_metrics_events(metrics)
      tracker = Tooling::Events::TrackPipelineEvents.new
      core = metrics[:core_metrics]

      tracker.send_event(
        "glci_predictive_tests_metrics",
        label: "test-count",
        value: core[:predicted_tests_count],
        property: predictive_tests_strategy
      )

      tracker.send_event(
        "glci_predictive_tests_metrics",
        label: "test-selection-accuracy",
        value: (core[:test_selection_accuracy] * 100).round(2),
        property: predictive_tests_strategy
      )

      tracker.send_event(
        "glci_predictive_tests_metrics",
        label: "changed-files-mapped-ratio",
        value: (core[:changed_files_mapped_ratio] * 100).round(2),
        property: predictive_tests_strategy
      )

      if core[:missed_failing_tests] > 0
        tracker.send_event(
          "glci_predictive_tests_metrics",
          label: "missed-failing-tests",
          value: core[:missed_failing_tests],
          property: predictive_tests_strategy
        )
        tracker.send_event(
          "glci_predictive_tests_metrics",
          label: "failure-miss-rate",
          value: (core[:failure_miss_rate] * 100).round(2),
          property: predictive_tests_strategy
        )
      end

    rescue StandardError => e
      puts "[predictive tests] Warning: Could not track metrics events: #{e.message}"
    end
  end
end

# rubocop:enable Gitlab/Json
