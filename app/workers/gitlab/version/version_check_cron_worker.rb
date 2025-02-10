# frozen_string_literal: true

require "base64"

module Gitlab
  module Version
    class VersionCheckCronWorker
      include ApplicationWorker

      idempotent!

      data_consistency :delayed

      feature_category :service_ping
      urgency :low
      sidekiq_options retry: 3, dead: false

      def perform
        response = Gitlab::HTTP.try_get(url)

        if response.present? && response.code == 200
          result = Gitlab::Json.parse(response.body)
          Rails.cache.write("version_check", result)
        else
          Gitlab::AppLogger.error('Version check failed', error: { code: response&.code, message: response&.body })
        end
      rescue JSON::ParserError => e
        Gitlab::AppLogger.error("Parsing version check response failed",
          error: { message: e.message, code: response&.code })
      end

      private

      def data
        { version: Gitlab::VERSION }
      end

      def url
        encoded_data = Base64.urlsafe_encode64(data.to_json)

        "#{host}/check.json?gitlab_info=#{encoded_data}"
      end

      def host
        'https://version.gitlab.com'
      end
    end
  end
end

GitlabServicePingWorker.prepend_mod
