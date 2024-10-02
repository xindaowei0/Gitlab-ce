# frozen_string_literal: true

module VsCode
  module Settings
    class SettingsFinder
      def initialize(current_user, setting_types, session_id = nil)
        @current_user = current_user
        @setting_types = setting_types
        @session_id = session_id
      end

      def execute
        relation = User.find(current_user.id).vscode_settings
        relation_by_session = relation.by_user(current_user.id, session_id)
        return relation_by_session unless setting_types.present?

        relation_by_session.by_setting_type(setting_types)
      end

      private

      attr_accessor :current_user, :setting_types, :session_id
    end
  end
end
