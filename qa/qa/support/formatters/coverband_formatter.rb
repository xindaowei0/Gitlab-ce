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
          @cov_api_endpoint = "#{Runtime::Scenario.gitlab_address}/api/v4/internal/coverage"
        end

        ::RSpec::Core::Formatters.register(
          self,
          :example_started,
          :example_finished,
          :stop
        )

        # Runs at the end of suite
        #
        # @param [RSpec::Core::Notifications::ExamplesNotification] notification
        # @return [void]
        def stop(_notification)
          logger.info("Saving test coverage mapping json file")

          save_test_mapping
        end

        # Example start event
        def example_started(_example_notification)
          response = nil
          logger.info("Clearing coverage data")
          QA::Support::Retrier.retry_until(max_attempts: 5, sleep_interval: 1) do
            resp = delete(cov_api_endpoint, headers: headers_access_token)
            next true if resp.code == 200

            logger.debug("Failed to clear coverage, code: #{resp.code}, body: #{resp.body}")
            false
          end
          logger.info("Cleared coverage data")
        rescue StandardError
          logger.error("Failed to clear coverage, code: #{response.code}, body: #{response.body}")
        end

        # Example finish event
        def example_finished(example_notification)
          response = nil
          logger.info("Fetching coverage data")
          QA::Support::Retrier.retry_until(max_attempts: 10, sleep_interval: 2) do
            response = get(cov_api_endpoint, headers: headers_access_token)
            coverage = JSON.parse(response.body)
            next true if response.code == 200 && coverage.any?

            if response.code != 200
              logger.debug("Fetching coverage data failed, code: #{response.code}, body: #{response.body}")
            end

            logger.debug("Fetching coverage data failed, no coverage data available") if coverage.empty?
            false
          end

          example_path = example_notification.example.metadata[:location]
          test_mapping[example_path] = JSON.parse(response.body) unless example_failed?(example_notification)
          logger.info("Coverage paths were stored in mapping hash")
        rescue StandardError
          logger.error("Failed to fetch coverage mapping, code: #{response.code}, body: #{response.body}")
        end

        def example_failed?(example_notification)
          example_notification.example.execution_result.status == :failed
        end

        # Save coverage test mapping file
        #
        # @return [void]
        def save_test_mapping
          file = "tmp/test-code-paths-mapping-#{ENV['CI_JOB_NAME_SLUG'] || 'local'}-#{SecureRandom.hex(6)}.json"
          # To write two different files in case of failed specs being retried

          File.write(file, test_mapping.to_json)
          logger.debug("Saved test code paths mapping to #{file}")
        rescue StandardError => e
          logger.error("Failed to save test code paths mapping, error: #{e}")
        end

        private

        attr_reader :test_mapping, :logger, :headers_access_token, :cov_api_endpoint
      end
    end
  end
end
