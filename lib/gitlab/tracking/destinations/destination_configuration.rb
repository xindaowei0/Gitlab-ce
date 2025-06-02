# frozen_string_literal: true

module Gitlab
  module Tracking
    module Destinations
      class DestinationConfiguration
        PRODUCT_USAGE_EVENT_COLLECT_ENDPOINT = 'https://events.gitlab.net'
        PRODUCT_USAGE_EVENT_COLLECT_ENDPOINT_STG = 'https://events-stg.gitlab.net'
        SNOWPLOW_MIRCO_DEFAULT_URI = 'http://localhost:9090'

        def self.snowplow_configuration
          new(snowplow_uri)
        end

        def self.snowplow_micro_configuration
          new(snowplow_micro_uri)
        end

        attr_reader :uri

        def initialize(collector_uri)
          @uri = collector_uri
        end

        def hostname
          return uri.host unless uri.port

          "#{uri.host}:#{uri.port}"
        end

        def port
          uri.port
        end

        def protocol
          uri.scheme
        end

        private_class_method def self.snowplow_micro_uri
          url = Gitlab.config.snowplow_micro.address
          scheme = Gitlab.config.gitlab.https ? 'https' : 'http'
          URI("#{scheme}://#{url}")
        rescue GitlabSettings::MissingSetting
          URI(SNOWPLOW_MIRCO_DEFAULT_URI)
        end

        private_class_method def self.snowplow_uri
          if Gitlab::CurrentSettings.snowplow_enabled? # rubocop:disable Cop/LineBreakAroundConditionalBlock -- Not sure why
            Addressable::URI.heuristic_parse(Gitlab::CurrentSettings.snowplow_collector_hostname, scheme: 'https')
          elsif Feature.enabled?(:use_staging_endpoint_for_product_usage_events, :instance)
            URI(PRODUCT_USAGE_EVENT_COLLECT_ENDPOINT_STG)
          else
            URI(PRODUCT_USAGE_EVENT_COLLECT_ENDPOINT)
          end
        end
      end
    end
  end
end
