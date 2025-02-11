# frozen_string_literal: true

# Enforces step-up authentication requirements for admin access
#
# This controller concern ensures users complete step-up authentication
# before accessing admin functionality. Include this module in admin
# controllers to enforce the authentication check.
#
# @example
#   class Admin::ApplicationController < ApplicationController
#     include EnforcesStepUpAuthentication
#   end
module EnforcesStepUpAuthentication
  extend ActiveSupport::Concern

  included do
    before_action :enforce_step_up_authentication
  end

  private

  def enforce_step_up_authentication
    return unless authentication_checks_required?

    authentication_result = step_up_auth_authenticated?
    return unless authentication_result == false

    handle_failed_authentication
  end

  def authentication_checks_required?
    # TODO Do we really need this?
    return false unless respond_to?(:current_user)
    return false if feature_disabled?
    return false if step_up_auth_not_required?
    return false if step_up_auth_authenticated?

    true
  end

  def feature_disabled?
    Feature.disabled?(:omniauth_step_up_auth_for_admin_mode, current_user)
  end

  def step_up_auth_not_required?
    !Gitlab::Auth::OAuth::StepUpAuthentication.required_for_admin_mode?
  end

  def step_up_auth_authenticated?
    return false unless session[:omniauth_step_up_auth]

    session[:omniauth_step_up_auth].any? do |_, auth_state|
      auth_state&.dig('admin_mode', :state) == :authenticated
    end
  end

  def handle_failed_authentication
    disable_admin_mode
    redirect_to(new_admin_session_path, notice: 'Step-up auth not successful')
  end

  # TODO Do we really need this?
  def disable_admin_mode
    current_user_mode.disable_admin_mode! if current_user_mode.admin_mode?
  end
end
