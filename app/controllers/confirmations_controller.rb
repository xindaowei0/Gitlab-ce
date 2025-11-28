# frozen_string_literal: true

class ConfirmationsController < Devise::ConfirmationsController
  include AcceptsPendingInvitations
  include GitlabRecaptcha
  include OneTrustCSP

  prepend_before_action :check_recaptcha, only: :create
  before_action :load_recaptcha, only: :new

  feature_category :user_management

  def almost_there
    flash[:notice] = nil
    render layout: "devise_empty"
  end

  # modified from Devise to use organization_id in query
  # https://github.com/heartcombo/devise/blob/c8a64b549c8b37e494eaca7be2def136a7e1b236/app/controllers/devise/confirmations_controller.rb
  def show
    self.resource = confirm_by_token(confirmation_params[:confirmation_token])
    yield resource if block_given?

    if resource.errors.empty?
      set_flash_message!(:notice, :confirmed)
      respond_with_navigational(resource) { redirect_to after_confirmation_path_for(resource_name, resource) }
    else
      respond_with_navigational(resource.errors, status: :unprocessable_entity) { render :new }
    end
  end

  protected

  def confirmation_params
    params.permit(:confirmation_token, :user_id)
  end

  # modified from Devise confirmable module to use organization_id in query
  # Devise comments removed
  # https://github.com/heartcombo/devise/blob/c8a64b549c8b37e494eaca7be2def136a7e1b236/lib/devise/models/confirmable.rb
  def confirm_by_token(confirmation_token)
    if confirmation_token.blank?
      confirmable = resource_class.new
      confirmable.errors.add(:confirmation_token, :blank)
      return confirmable
    end

    confirmable = resource_class.find_first_by_auth_conditions(
      **auth_conditions(confirmation_token)
    )

    unless confirmable
      confirmation_digest = Devise.token_generator.digest(self, :confirmation_token, confirmation_token)
      confirmable = resource_class.find_or_initialize_with_errors(
        *options_for_find_or_initialize_by(confirmation_digest)
      )
    end

    confirmable.confirm if confirmable.persisted?
    confirmable
  end

  def after_resending_confirmation_instructions_path_for(resource)
    return users_almost_there_path unless Gitlab::CurrentSettings.email_confirmation_setting_soft?

    stored_location_for(resource) || dashboard_projects_path
  end

  def after_confirmation_path_for(_resource_name, resource)
    accept_pending_invitations

    # incoming resource can either be a :user or an :email
    if signed_in?(:user)
      after_sign_in(resource)
    else
      Gitlab::AppLogger.info(
        "Email Confirmed: username=#{resource.username} email=#{resource.email} ip=#{request.remote_ip}"
      )
      flash[:notice] = flash[:notice] + _(" Please sign in.")
      sign_in_path(resource)
    end
  end

  def auth_conditions(confirmation_token)
    if resource_class == User
      {
        organization_id: Current.organization.id,
        confirmation_token: confirmation_token
      }
    elsif resource_class == Email
      {
        user_id: confirmation_params[:user_id],
        confirmation_token: confirmation_token
      }
    else
      { confirmation_token: confirmation_token }
    end
  end

  def options_for_find_or_initialize_by(confirmation_token)
    if resource_class == User
      [
        [:organization_id, :confirmation_token],
        { organization_id: ::Current.organization.id, confirmation_token: confirmation_token }
      ]
    elsif resource_class == Email
      [
        [:user_id, :confirmation_token],
        { user_id: confirmation_params[:user_id], confirmation_token: confirmation_token }
      ]
    else
      [
        [:confirmation_token],
        { confirmation_token: confirmation_token }
      ]
    end
  end

  def sign_in_path(user)
    new_session_path(:user, anchor: 'login-pane', invite_email: resource.email)
  end

  def check_recaptcha
    return unless resource_params[:email].present?

    super
  end

  def after_sign_in(resource)
    after_sign_in_path_for(resource)
  end

  def context_user
    resource
  end
end

ConfirmationsController.prepend_mod_with('ConfirmationsController')
