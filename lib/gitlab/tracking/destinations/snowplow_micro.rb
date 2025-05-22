# frozen_string_literal: true
#
module Gitlab
  module Tracking
    module Destinations
      class SnowplowMicro < Snowplow
        include ::Gitlab::Utils::StrongMemoize
        extend ::Gitlab::Utils::Override

        delegate :flush, to: :tracker

        DEFAULT_URI = 'http://localhost:9090'

        override :snowplow_options
        def snowplow_options(group)
          super.merge(
            protocol: uri.scheme,
            port: uri.port,
            forceSecureTracker: false # Using camel case as this key will be used only in JavaScript
          )
        end

        override :enabled?
        def enabled?
          true
        end

        override :hostname
        def hostname
          "#{uri.host}:#{uri.port}"
        end

        def uri
          url = Gitlab.config.snowplow_micro.address
          scheme = Gitlab.config.gitlab.https ? 'https' : 'http'
          URI("#{scheme}://#{url}")
        rescue GitlabSettings::MissingSetting
          URI(DEFAULT_URI)
        end
        strong_memoize_attr :uri

        private

        override :cookie_domain
        def cookie_domain
          '.gitlab.com'
        end

        override :protocol
        def protocol
          uri.scheme
        end
      end
    end
  end
end
