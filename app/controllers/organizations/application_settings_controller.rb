# frozen_string_literal: true

module Organizations
  class ApplicationSettingsController < ApplicationController
    feature_category :cell

    before_action :authorize_admin_organization!

    def general; end
  end
end
