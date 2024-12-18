# frozen_string_literal: true

require "fog/google"

module QA
  module Support
    class KnapsackReport
      PROJECT = "gitlab-qa-resources"
      BUCKET = "knapsack-reports"
      FALLBACK_REPORT = "knapsack/master_report.json"
      PATTERN_VAR_NAME = "KNAPSACK_TEST_FILE_PATTERN"
      DEFAULT_TEST_PATTERN = "qa/specs/features/**/*_spec.rb"
      EXAMPLE_RUNTIMES_PATH = "example_runtimes"

      class << self
        delegate :configure!, :upload_example_runtimes, :merged_report, to: :new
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

      # Create knapsack report based on example runtime data
      #
      # @return [void]
      def create_report
        raise StandardError, "Fallback report only"
      rescue StandardError => e
        ENV["KNAPSACK_REPORT_PATH"] = FALLBACK_REPORT
        logger.warn("Failed to fetch latest knapsack report: #{e}")
        logger.warn("Falling back to '#{FALLBACK_REPORT}'")
      end

      # Create and upload custom report based on data from JsonFormatter report files
      #
      # @param glob [String]
      # @return [void]
      def upload_example_runtimes(glob)
        raise "QA_RUN_TYPE must be set for custom report" unless run_type

        reports = Pathname.glob(glob).select { |file| file.extname == ".json" }
        raise "Glob '#{glob}' did not contain any valid report files!" if reports.empty?

        logger.info("Processing '#{reports.size}' report files")
        report = example_runtimes(reports).sort.to_h

        file = "#{EXAMPLE_RUNTIMES_PATH}/#{run_type}.json"
        logger.info("Uploading example runtime report '#{file}'")
        client.put_object(BUCKET, file, JSON.pretty_generate(report))
      end

      # Merged example runtime data from all report files
      #
      # @return [Hash<String, Number>]
      def merged_runtime_data
        return @merged_runtime_data if @merged_runtime_data

        logger.info("Fetching all example runtime data from GCS '#{BUCKET}' bucket")
        items = client.list_objects(BUCKET, prefix: EXAMPLE_RUNTIMES_PATH).items
        logger.info("Fetched example runtime files #{items.map(&:name)}, creating merged knapsack report")
        @merged_runtime_data = client.list_objects(BUCKET, prefix: EXAMPLE_RUNTIMES_PATH).items
          .each_with_object({}) do |report, runtimes|
            json = JSON.parse(client.get_object(BUCKET, report.name)[:body])

            # merge report and keep only the longest runtime
            json.each { |id, runtime| runtimes[id] = runtime unless (runtimes[id] || 0) > runtime }
          end
      end

      # Create merged knapsack report from example runtimes reports
      #
      # @return [Hash<String, Number>]
      def merged_report
        merged_runtime_data.each_with_object(Hash.new { |hsh, key| hsh[key] = 0 }) do |(id, runtime), spec_runtimes|
          file_path = id.match(/(\S+)\[\S+\]/)[1].gsub("./", "")

          spec_runtimes[file_path] += runtime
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
        ENV["KNAPSACK_REPORT_PATH"] = FALLBACK_REPORT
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

      # Base path of knapsack report
      #
      # @return [String]
      def report_base_path
        @report_base_path ||= "knapsack"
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

      # Get example runtimes from JsonFormatter report files
      #
      # @param reports [Array<Pathname>]
      # @return [Hash<Number>]
      def example_runtimes(reports)
        reports
          .flat_map { |report| JSON.load_file(report, symbolize_names: true) }
          .each_with_object({}) do |json, runtimes|
            json[:examples].each do |ex|
              next unless ex[:status] == "passed" && !ex[:ignore_runtime_data]

              # keep the longest running example
              runtimes[ex[:id]] = ex[:run_time] unless (runtimes[:id] || 0) > ex[:run_time]
            end
          end
      end
    end
  end
end
