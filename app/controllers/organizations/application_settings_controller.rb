# frozen_string_literal: true

module Organizations
  class ApplicationSettingsController < ApplicationController
    feature_category :cell

    before_action :authorize_admin_organization!
    before_action :set_application_setting

    def update
      render json: { message: 'Application settings saved successfully' }
    end

    def general; end

    private

    def set_application_setting
      # This would be set to the organization application settings instead
      @application_setting = ApplicationSetting.current_without_cache
    end
  end
end
