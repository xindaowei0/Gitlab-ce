# frozen_string_literal: true

require 'json'

module QA
  module Support
    module Formatters
      # RSpec formatter to map E2E specs to diff files
      class CoverbandFormatter < ::RSpec::Core::Formatters::BaseFormatter
        include Support::API

        def initialize(output)
          super
          @test_mapping = Hash.new { |hsh, key| hsh[key] = [] }
          @logger = Runtime::Logger.logger
          @headers_access_token = { "PRIVATE-TOKEN" => Runtime::Env.admin_personal_access_token }
        end

        ::RSpec::Core::Formatters.register(
          self,
          :example_started,
          :example_finished, :stop
        )

        # Runs at the end of suite
        #
        # @param [RSpec::Core::Notifications::ExamplesNotification] notification
        # @return [void]
        def stop(_notification)
          logger.info("At the end of the suite run, store mapping json")

          save_test_mapping
        end

        # Example start event
        def example_started(_example_notification)
          QA::Support::Retrier.retry_until(max_attempts: 5, sleep_interval: 1, message: "Retry clear coverage") do
            resp = delete("#{Runtime::Scenario.gitlab_address}/api/v4/internal/coverage",
              headers: headers_access_token)
            resp.code == 200
          end
          logger.info("Cleared coverage before example starts")
        rescue StandardError => e
          logger.error("Failed to clear coverage. Exception trace: #{e}")
        end

        # Example finish event
        def example_finished(example_notification)
          coverage = nil
          QA::Support::Retrier.retry_until(max_attempts: 5, sleep_interval: 10, message: "Retry fetch coverage") do
            coverage = get("#{Runtime::Scenario.gitlab_address}/api/v4/internal/coverage",
              headers: headers_access_token)
            logger.info("GET Response from coverage api: #{coverage.code}")
            coverage.code == 200 && !JSON.parse(coverage.body).empty?
          end

          example_path = example_notification.example.metadata[:location]
          test_mapping[example_path] = JSON.parse(coverage.body) unless example_failed?(example_notification)

          logger.info("Clearing coverage after store")

          QA::Support::Retrier.retry_until(max_attempts: 5, sleep_interval: 1, message: "Retry clear coverage") do
            resp = delete("#{Runtime::Scenario.gitlab_address}/api/v4/internal/coverage",
              headers: headers_access_token)
            logger.info("DELETE Response from coverage api: #{resp.code}")
            resp.code == 200
          end
        rescue StandardError => e
          logger.error("Failed to fetch coverage mapping. Trace: #{e}")
        end

        def example_failed?(example_notification)
          example_notification.example.execution_result.status == :failed
        end

        # Save metrics in json file
        #
        # @return [void]
        def save_test_mapping
          return unless QA::Runtime::Env.coverband_enabled?

          file = "tmp/test-code-paths-mapping-#{ENV['CI_JOB_NAME_SLUG'] || 'local'}-#{SecureRandom.hex(6)}.json"
          # To write two different files in case of failed specs being retried

          File.write(file, test_mapping.to_json) && logger.debug("Saved test code paths mapping to #{file}")
        rescue StandardError => e
          logger.error("Failed to save test code paths mapping, error: #{e}")
        end

        private

        attr_reader :test_mapping, :logger, :headers_access_token
      end
    end
  end
end
