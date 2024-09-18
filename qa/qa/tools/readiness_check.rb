# frozen_string_literal: true

module QA
  module Tools
    class ReadinessCheck
      include Support::API

      def self.validate!(wait: 60)
        new.validate!(wait: wait)
      end

      # Validate GitLab instance readiness using readiness api endpoint: https://docs.gitlab.com/ee/administration/monitoring/health_check.html#readiness
      #
      # @param [Integer] wait number of seconds to wait for response
      # @return [void]
      def validate!(wait: 60)
        response = nil

        Support::Retrier.retry_until(
          max_duration: wait,
          sleep_interval: 1,
          raise_on_failure: false,
          retry_on_exception: true
        ) do
          response = get(url)

          response.code == Support::API::HTTP_STATUS_OK
        end

        unless response&.body
          raise "Gitlab readiness check failed, failed to obtain a valid readiness response from #{url} within #{wait}s"
        end

        raise "GitLab readiness check failed:\n#{response.body}" unless response.code == Support::API::HTTP_STATUS_OK
      end

      private

      def url
        @url ||= "#{Support::GitlabAddress.address_with_port(with_default_port: false)}/-/readiness?all=1"
      end
    end
  end
end
