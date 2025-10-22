# frozen_string_literal: true

module Profiles
  class PasskeysController < Profiles::ApplicationController
    before_action :check_passkeys_available!
    skip_before_action :check_two_factor_requirement

    feature_category :system_access

    def new
      setup_passkey_registration_page
    end

    def create
      @passkey = Authn::Passkey::RegisterService.new(
        current_user,
        device_registration_params,
        session[:challenge]
      ).execute

      if @passkey.persisted?
        session.delete(:challenge)

        notice = _("Passkey added successfully! Next time you sign in, select the sign-in with passkey option.")
        redirect_to profile_two_factor_auth_path, notice: notice
      else
        render :new
      end
    end

    def destroy
      Authn::Passkey::DestroyService.new(current_user, current_user, destroy_params[:id]).execute

      redirect_to profile_two_factor_auth_path, status: :found, notice: _("Passkey has been deleted!")
    end

    private

    def check_passkeys_available!
      render_404 unless Feature.enabled?(:passkeys, current_user)
    end

    def setup_passkey_registration_page
      @passkey ||= WebauthnRegistration.passkey.new
      @passkeys ||= get_passkeys

      current_user.user_detail.update!(webauthn_xid: WebAuthn.generate_user_id) unless current_user.webauthn_xid

      options = webauthn_options
      session[:challenge] = options.challenge

      gon.push(webauthn: { options: options })

      render :new
    end

    def get_passkeys
      current_user.passkeys.map do |passkey|
        {
          name: passkey.name,
          created_at: passkey.created_at,
          last_used_at: passkey.last_used_at,
          delete_path: profile_passkey_path(passkey)
        }
      end
    end

    def webauthn_options
      WebAuthn::Credential.options_for_create(
        user: {
          id: current_user.webauthn_xid,
          name: current_user.username,
          display_name: current_user.name
        },
        exclude: current_user.get_all_webauthn_credential_ids,
        authenticator_selection: {
          user_verification: 'required',
          resident_key: 'required'
        },
        rp: { name: 'GitLab' },
        extensions: { credProps: true }
      )
    end

    def device_registration_params
      params.require(:device_registration).permit(:device_response, :name)
    end

    def destroy_params
      params.permit(:id)
    end
  end
end
