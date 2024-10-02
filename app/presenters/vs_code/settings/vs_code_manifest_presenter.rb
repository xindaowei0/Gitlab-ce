# frozen_string_literal: true

module VsCode
  module Settings
    class VsCodeManifestPresenter < Gitlab::View::Presenter::Simple
      attr_reader :settings, :session_id

      def initialize(settings, session_id = nil)
        @settings = settings
        @session_id = session_id
      end

      def latest
        latest_settings_map = {}
        # There is a default machine stored
        latest_settings_map['machines'] = DEFAULT_MACHINE[:uuid]

        return latest_settings_map if settings.empty?

        persisted_settings = settings.each_with_object({}) do |setting, hash|
          hash[setting.setting_type] = setting.uuid
        end

        latest_settings_map.merge(persisted_settings)
      end

      def session
        session_id || DEFAULT_SESSION
      end
    end
  end
end
