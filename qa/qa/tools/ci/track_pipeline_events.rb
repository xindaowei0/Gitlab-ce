# frozen_string_literal: true

module QA
  module Tools
    module Ci
      class TrackPipelineEvents
        include Helpers

        def initialize(tests)
          @tests = tests
          @event_name = "e2e_tests_selected_for_execution_gitlab_pipeline"
          @url = "https://gitlab.com/api/v4/usage_data/track_event"
          @headers_access_token = {
            "PRIVATE-TOKEN" => Runtime::User::Data.admin_api_token || Runtime::User::Data::DEFAULT_ADMIN_API_TOKEN
          }
        end

        def send_event
          response = QA::Support::API.post(url: url, payload: request_body, headers: headers_access_token)
          if response.code == 200
            logger.info("successfully sent data to #{event_name}")
          else
            logger.debug("failed event tracking: #{response.code}, body: #{response.body}")
          end
        end

        private

        attr_reader :tests, :event_name, :url, :headers_access_token

        def request_body
          {
            event: event_name,
            send_to_snowplow: true,
            namespace_id: 9970,
            project_id: 278964,
            additional_properties:
              {
                label: set_label,
                value: set_value
              }
          }
        end

        def set_label
          check_empty_or_nil? ? 'non-selective' : 'selective'
        end

        def set_value
          check_empty_or_nil? ? 0 : tests.count
        end

        def check_empty_or_nil?
          tests.nil? || tests.empty?
        end
      end
    end
  end
end
