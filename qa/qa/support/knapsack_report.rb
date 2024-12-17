# frozen_string_literal: true

require "fog/google"

module QA
  module Support
    class KnapsackReport
      PROJECT = "gitlab-qa-resources"
      BUCKET = "knapsack-reports"
      REPORT_PATH = "knapsack/master_report.json"
      PATTERN_VAR_NAME = "KNAPSACK_TEST_FILE_PATTERN"
      DEFAULT_TEST_PATTERN = "qa/specs/features/**/*_spec.rb"

      class << self
        delegate :configure!,
          :download_report,
          :upload_report,
          :upload_custom_report,
          :merged_report,
          to: :new
      end

      # Configure knapsack report
      #
      # * Setup variables
      # * Fetch latest report
      #
      # @return [void]
      def configure!
        return unless QA::Runtime::Env.knapsack?

        setup_logger!
        setup_environment!
      end

      # Create and upload custom report based on data from JsonFormatter report files
      #
      # @param glob [String]
      # @return [void]
      def upload_custom_report(glob)
        raise "QA_RUN_TYPE must be set for custom report" unless run_type

        reports = Pathname.glob(glob).select { |file| file.extname == ".json" }
        return logger.error("Glob '#{glob}' did not contain any valid report files!") if reports.empty?

        logger.info("Processing '#{reports.size}' report files")
        runtimes = reports
          .flat_map { |report| JSON.load_file(report, symbolize_names: true) }
          .each_with_object(Hash.new { |hsh, key| hsh[key] = { ids: [], run_time: 0 } }) do |json, runtimes|
            json[:examples]
              .select { |ex| ex[:status] == "passed" && !ex[:ignore_runtime_data] }
              .each do |ex|
                path = ex[:file_path].gsub("./", "")
                # do not sum runtime if specific id has been already recorded
                # this can happen if same test is executed within multiple jobs using different gitlab configurations
                next if runtimes[path][:ids].include?(ex[:id])

                runtimes[path][:run_time] += ex[:run_time]
                runtimes[path][:ids] << ex[:id]
              end
          end

        report = runtimes
          .transform_values { |val| val[:run_time] }
          .sort_by { |_k, v| v } # sort report by execution time
          .to_h

        file = "#{run_type}.json"
        logger.info("Uploading combined runtime report '#{file}'")
        client.put_object(BUCKET, file, JSON.pretty_generate(report))
      end

      # Single merged knapsack report
      #
      # @return [Hash]
      def merged_report
        logger.info("Fetching all knapsack reports from GCS '#{BUCKET}' bucket")
        client.list_objects(BUCKET).items.each_with_object({}) do |report, hash|
          json = JSON.parse(client.get_object(BUCKET, report.name)[:body])

          # merge report and keep only the longest runtime
          json.each { |spec, runtime| hash[spec] = runtime unless (hash[spec] || 0) > runtime }
        end
      end

      private

      delegate :run_type, to: QA::Runtime::Env

      # Setup knapsack logger
      #
      # @return [void]
      def setup_logger!
        Knapsack.logger = logger
      end

      # Set knapsack environment variables
      #
      # @return [void]
      def setup_environment!
        ENV["KNAPSACK_TEST_DIR"] = "qa/specs/features"
        ENV["KNAPSACK_REPORT_PATH"] = REPORT_PATH
        return unless ENV[PATTERN_VAR_NAME].blank?

        ENV[PATTERN_VAR_NAME] = DEFAULT_TEST_PATTERN
      end

      # Logger instance
      #
      # @return [ActiveSupport::Logger]
      def logger
        QA::Runtime::Logger.logger
      end

      # GCS client
      #
      # @return [Fog::Storage::GoogleJSON]
      def client
        @client ||= Fog::Storage::Google.new(google_project: PROJECT, **gcs_credentials)
      end

      # GCS credentials json
      #
      # @return [Hash]
      def gcs_credentials
        json_key = ENV["QA_KNAPSACK_REPORT_GCS_CREDENTIALS"] || raise(
          "QA_KNAPSACK_REPORT_GCS_CREDENTIALS env variable is required!"
        )
        return { google_json_key_location: json_key } if File.exist?(json_key)

        { google_json_key_string: json_key }
      end
    end
  end
end
