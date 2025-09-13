# frozen_string_literal: true

module EmailOtpHelper
  include Gitlab::Utils::StrongMemoize

  # Used by frontend to decide if we should render the "skip for now" button
  def permitted_to_skip_email_otp_in_grace_period?(user)
    Feature.enabled?(:email_based_mfa, user) &&
      trusted_ip_address?(user) &&
      !treat_as_locked?(user) &&
      in_email_otp_grace_period?(user)
  end

  def trusted_ip_address?(user)
    AuthenticationEvent.initial_login_or_known_ip_address?(user, request.ip)
  end

  def treat_as_locked?(user)
    # A user can have #access_locked? return false, but we still want
    # to treat as locked during sign in if they were sent an unlock
    # token in the past.
    # See https://docs.gitlab.com/security/unlock_user/#gitlabcom-users
    # and https://gitlab.com/gitlab-org/gitlab/-/issues/560080.
    user.access_locked? || user.unlock_token.present?
  end

  def in_email_otp_grace_period?(user)
    now = Time.zone.now
    email_otp_required_after = user.email_otp_required_after

    return false unless email_otp_required_after.present? && email_otp_required_after >= now

    # Reminder that `between` is inclusive
    now.between?(
      email_otp_required_after - 30.days,
      email_otp_required_after
    )
  end
end
