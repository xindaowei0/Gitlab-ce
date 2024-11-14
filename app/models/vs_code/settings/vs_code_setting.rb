# frozen_string_literal: true

module VsCode
  module Settings
    class VsCodeSetting < ApplicationRecord
      belongs_to :user, inverse_of: :vscode_settings

      validates :settings_context_hash,
        length: { maximum: 255 },
        uniqueness: { scope: [:user_id, :setting_type] }
      validates :setting_type, presence: true,
        inclusion: { in: SETTINGS_TYPES },
        uniqueness: { scope: [:user_id, :settings_context_hash] }
      validates :content, :uuid, :version, presence: true

      scope :by_setting_type, ->(setting_type, settings_context_hash = nil) {
        settings = where(setting_type: setting_type)

        settings.filter_map do |setting|
          if (setting.setting_type == 'extensions' && setting.settings_context_hash == settings_context_hash) || setting.setting_type != 'extensions'
            setting
          end
        end
      }
      scope :by_user, ->(user) { where(user: user) }
      scope :by_uuid, ->(uuid) { where(uuid: uuid) }
    end
  end
end
