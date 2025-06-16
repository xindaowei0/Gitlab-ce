# frozen_string_literal: true

require 'tmpdir'

require_relative '../find_changes'
require_relative '../find_tests'
require_relative '../find_files_using_feature_flags'
require_relative '../mappings/graphql_base_type_mappings'
require_relative '../mappings/js_to_system_specs_mappings'
require_relative '../mappings/partial_to_views_mappings'
require_relative '../mappings/view_to_js_mappings'
require_relative '../mappings/view_to_system_specs_mappings'
require_relative '../events/track_pipeline_events'
require_relative '../helpers/file_handler'

module Tooling
  module PredictiveTests
    class TestSelector
      def initialize(
        frontend_fixtures_mapping_path:,
        rspec_matching_test_files_path:,
        rspec_views_including_partials_path:,
        rspec_matching_js_files_path:,
        rspec_changed_files_path: nil
      )
        @rspec_matching_test_files_path = rspec_matching_test_files_path
        @rspec_views_including_partials_path = rspec_views_including_partials_path
        @frontend_fixtures_mapping_path = frontend_fixtures_mapping_path
        @rspec_matching_js_files_path = rspec_matching_js_files_path
        @rspec_changed_files_path = if rspec_changed_files_path.nil? || rspec_changed_files_path.empty?
                                      "#{Dir.tmpdir}/rspec_changed_files.txt"
                                    else
                                      rspec_changed_files_path
                                    end
      end

      def execute
        Tooling::FindChanges.new(
          from: :api,
          changed_files_pathname: rspec_changed_files_path
        ).execute

        Tooling::FindFilesUsingFeatureFlags.new(changed_files_pathname: rspec_changed_files_path).execute
        Tooling::FindTests.new(rspec_changed_files_path, rspec_matching_test_files_path).execute
        Tooling::Mappings::ViewToJsMappings.new(rspec_changed_files_path, rspec_matching_js_files_path).execute
        Tooling::FindTests.new(rspec_views_including_partials_path, rspec_matching_test_files_path).execute
        Tooling::Mappings::JsToSystemSpecsMappings.new(rspec_changed_files_path, rspec_matching_test_files_path).execute
        Tooling::Mappings::GraphqlBaseTypeMappings.new(rspec_changed_files_path, rspec_matching_test_files_path).execute
        Tooling::Mappings::ViewToSystemSpecsMappings.new(rspec_changed_files_path,
          rspec_matching_test_files_path
        ).execute
        Tooling::Mappings::PartialToViewsMappings.new(
          rspec_changed_files_path,
          rspec_views_including_partials_path
        ).execute
        Tooling::FindChanges.new(
          from: :changed_files,
          changed_files_pathname: rspec_changed_files_path,
          predictive_tests_pathname: rspec_matching_test_files_path,
          frontend_fixtures_mapping_pathname: frontend_fixtures_mapping_path
        ).execute
      end

      private

      attr_reader :rspec_matching_test_files_path,
        :rspec_views_including_partials_path,
        :frontend_fixtures_mapping_path,
        :rspec_matching_js_files_path,
        :rspec_changed_files_path
    end
  end
end
