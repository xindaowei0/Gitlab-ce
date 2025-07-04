# frozen_string_literal: true

module Observability
  class GroupO11ySetting < ApplicationRecord
    belongs_to :group, inverse_of: :observability_group_o11y_setting

    validates :url, presence: true, length: { maximum: 255 }, addressable_url: true
    validates :email, presence: true
    validate :validate_email_format
    encrypts :password, :secret_key
    validates :password, presence: true, length: { maximum: 510 }
    validates :secret_key, presence: true, length: { maximum: 510 }

    def validate_email_format
      return unless email

      return if ValidateEmail.valid?(email)

      errors.add(:email, I18n.t(:invalid, scope: 'valid_email.validations.email'))
    end
  end
end
