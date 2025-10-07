# frozen_string_literal: true

module Authn
  module EmailOtpEnrollment
    extend ActiveSupport::Concern

    def can_modify_email_otp_enrollment?
      email_otp_enrollment_restriction.nil?
    end

    def email_otp_enrollment_restriction
      return :uses_external_authenticator if password_automatically_set?
      return :group_2fa_enforcement       if require_two_factor_authentication_from_group?
      return :instance_2fa_enforcement    if Gitlab::CurrentSettings.require_two_factor_authentication?
      return :future_enforcement          if email_otp_required_after&.future?
      return :two_factor_required         if must_require_email_otp?

      nil
    end

    # Modifies email_otp_required_after to match the user's
    # restrictions based on other enabled features.
    #
    # Disables Email OTP as a fallback when 2FA enabled and enforced by
    # Group or Instance Policy, or enables it when required as a
    # minimum.
    #
    # Does not save the record.
    def set_email_otp_required_after_based_on_restrictions
      return unless otp_required_for_login_changed? ||
        email_otp_required_after_changed?

      return unless Feature.enabled?(:email_based_mfa, self)

      if must_disable_email_otp?
        self.email_otp_required_after = nil
      elsif must_require_email_otp?
        # If the value existed and was being set to nil, set it back.
        # Otherwise, set it to now (instant enforcement).
        self.email_otp_required_after = email_otp_required_after_was || Time.current
      end
    end

    # Validates the presence or absence of email_otp_required_after
    # depending on other enabled features.
    # This method is the "validate" version of #set_email_otp_required_after_based_on_restrictions
    # above.
    def validate_email_otp_required_after
      return unless otp_required_for_login_changed? ||
        email_otp_required_after_changed?

      return unless Feature.enabled?(:email_based_mfa, self)

      if two_factor_enabled?
        if has_mandatory_two_factor_policy? && email_otp_required_after.present?
          errors.add(:email_otp_required_after,
            _('is not permitted when 2FA is enforced by a policy'))
        end
      elsif email_otp_required_after.blank? && must_require_email_otp?
        errors.add(:email_otp_required_after,
          _('is required when 2FA disabled'))
      end
    end

    private

    def has_mandatory_two_factor_policy?
      Gitlab::CurrentSettings.require_two_factor_authentication? ||
        require_two_factor_authentication_from_group?
    end

    def must_disable_email_otp?
      two_factor_enabled? && has_mandatory_two_factor_policy?
    end

    def must_require_email_otp?
      !password_automatically_set? &&
        !two_factor_enabled? &&
        Gitlab::CurrentSettings.require_minimum_email_based_otp_for_users_with_passwords?
    end
  end
end

::Authn::EmailOtpEnrollment.prepend_mod
