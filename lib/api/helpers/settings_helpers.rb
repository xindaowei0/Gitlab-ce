# frozen_string_literal: true

module API
  module Helpers
    module SettingsHelpers
      extend ActiveSupport::Concern
      extend Grape::API::Helpers

      params :optional_params_ce do
        optional :snowplow_enabled, type: Grape::API::Boolean, desc: 'Enable Snowplow'

        given snowplow_enabled: ->(val) { val } do
          requires :snowplow_collector_uri, type: String, desc: 'Snowplow Collector URI'
          optional :snowplow_cookie_domain, type: String, desc: 'Snowplow cookie domain'
          optional :snowplow_site_id, type: String, desc: 'Snowplow Site/Application ID'
        end
      end

      params :optional_params_ee do
      end

      params :optional_params do
        use :optional_params_ce
        use :optional_params_ee
      end

      def self.optional_attributes
        [*::ApplicationSettingsHelper.visible_attributes,
         *::ApplicationSettingsHelper.external_authorization_service_attributes,
         :performance_bar_allowed_group_id].freeze
      end
    end
  end
end
