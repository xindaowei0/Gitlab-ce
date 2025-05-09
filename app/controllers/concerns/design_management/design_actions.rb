# frozen_string_literal: true

module DesignManagement
  module DesignActions
    extend ActiveSupport::Concern

    included do
      before_action :authorize_read_design!

      feature_category :design_management
      urgency :low
    end

    private

    def authorize_read_design!
      access_denied! unless can?(current_user, :read_design, design)
    end

    def design
      @design ||= container.designs.find(params.permit(:design_id))
    end

    def sha
      params.permit(:sha).presence
    end
  end
end
