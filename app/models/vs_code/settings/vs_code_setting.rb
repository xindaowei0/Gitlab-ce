# frozen_string_literal: true

module VsCode
  module Settings
    class VsCodeSetting < ApplicationRecord
      belongs_to :user, inverse_of: :vscode_settings

      validates :session_id,
        uniqueness: { scope: [:user_id, :setting_type] }
      validates :setting_type, presence: true,
        inclusion: { in: SETTINGS_TYPES },
        uniqueness: { scope: [:user, :session_id] }
      validates :content, :uuid, :version, presence: true

      scope :by_setting_type, ->(setting_type) { where(setting_type: setting_type) }
      scope :by_user, ->(user, session_id) { where(user: user, session_id: session_id) }
    end
  end
end
