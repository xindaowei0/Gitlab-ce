# frozen_string_literal: true

module Groups
  class ImportHistoriesController < Groups::ApplicationController
    feature_category :importers
    urgency :low

    before_action :authorize_admin_group!
    before_action do
      render_404 unless Feature.enabled?(:import_history_visibility, @group)
    end

    def show
      respond_to do |format|
        format.html
      end
    end
  end
end
