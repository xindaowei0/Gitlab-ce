# frozen_string_literal: true

module Profiles
  class PasskeysController < Profiles::ApplicationController
    skip_before_action :check_two_factor_requirement

    before_action :ensure_passkeys_available!
    before_action :ensure_verified_primary_email, only: [:create]
    before_action :validate_current_password,
      only: [:create, :destroy],
      if: :current_password_required?

    helper_method :current_password_required?

    feature_category :system_access

    include SafeFormatHelper

    def new
      # TODO: Add any needed controller code
    end

    def create
      # TODO: Add any needed controller code
    end

    def destroy
      # TODO: Add any needed controller code
    end

    private

    def ensure_passkeys_available!
      render_404 unless Feature.enabled?(:passkeys, current_user)
    end
  end
end
