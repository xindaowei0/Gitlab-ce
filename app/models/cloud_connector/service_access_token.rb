# frozen_string_literal: true

module CloudConnector
  class ServiceAccessToken < ApplicationRecord
    include Gitlab::EncryptedAttribute

    self.table_name = 'service_access_tokens'

    scope :expired, -> { where('expires_at < :now', now: Time.current) }
    scope :active, -> { where('expires_at > :now', now: Time.current) }

    encrypts :token

    validates :token, :expires_at, presence: true

    def expired?
      expires_at.past?
    end

    def refresh_required?
      expires_at < 2.days.from_now
    end
  end
end
