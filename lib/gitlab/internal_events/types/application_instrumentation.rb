# frozen_string_literal: true

module Gitlab
  module InternalEvents
    module Types
      class ApplicationInstrumentation < SimpleDelegator
        SNOWPLOW_EMITTER_BUFFER_SIZE = 100
        DEFAULT_BUFFER_SIZE = 1

        def track
          self.class.gitlab_sdk_client&.tap do |client|
            client.identify(id(user))
            client.track(event_name, {
              project_id: id(project),
              namespace_id: id(namespace),
              **{ additional_properties: additional_properties.presence }.compact
            })
          end
        end

        class << self
          include Gitlab::Utils::StrongMemoize

          def gitlab_sdk_client
            app_id = ENV['GITLAB_ANALYTICS_ID']
            host = ENV['GITLAB_ANALYTICS_URL']

            return unless app_id.present? && host.present?

            buffer_size = if Feature.enabled?(:internal_events_batching) # rubocop:disable Gitlab/FeatureFlagWithoutActor -- instance level flag
                            SNOWPLOW_EMITTER_BUFFER_SIZE
                          else
                            DEFAULT_BUFFER_SIZE
                          end

            GitlabSDK::Client.new(app_id: app_id, host: host, buffer_size: buffer_size)
          end
          strong_memoize_attr :gitlab_sdk_client
        end
      end
    end
  end
end
