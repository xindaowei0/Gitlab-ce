# frozen_string_literal: true

module QA
  module Resource
    module Ci
      class InstanceRunner < UserRunners
        uses_admin_api_client

        attribute :runner_type do
          'instance_type'
        end

        private

        def runner(*)
          fail_msg = "Wait for runner '#{name}' to register in GitLab instance"
          Support::Retrier.retry_until(max_duration: 60, sleep_interval: 1, message: fail_msg) do
            reload!&.api_response
          end
        end
      end
    end
  end
end
