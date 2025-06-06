# frozen_string_literal: true

module Explore
  class WorkflowController < Explore::ApplicationController
    feature_category :not_owned # rubocop:todo Gitlab/AvoidFeatureCategoryNotOwned -- unknown
    before_action :check_feature_flag

    def index
      render 'show'
    end

    private

    def check_feature_flag
      render_404 unless Feature.enabled?(:global_workflow_catalog, current_user)
    end
  end
end
