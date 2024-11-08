# frozen_string_literal: true

module Groups
  class AiController < Groups::ApplicationController
    before_action :group
    before_action :authenticate_user!

    feature_category :ai
    urgency :low

    def checks
      respond_to do |format|
        format.json do
          subscription = ::GitlabSubscriptions::Features.new
          features_available = subscription.feature_available?(:ai_assisted_code_suggestions, group)

          render json: {
            ai_features_available: features_available,
            subscription_plan: group.actual_plan_name,
            message: features_message(features_available)
          }
        end
      end
    end

    private

    def features_message(available)
      if available
        _('AI features are available for this group')
      else
        _('AI features are not available with your current subscription plan')
      end
    end
  end
end