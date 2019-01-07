# frozen_string_literal: true

class Projects::ErrorTrackingController < Projects::ApplicationController
  before_action :check_feature_flag!
  before_action :authorize_read_environment!
  before_action :push_feature_flag_to_frontend

  POLLING_INTERVAL = 30_000

  def index
    respond_to do |format|
      format.html
      format.json do
        set_polling_interval
        render_json
      end
    end
  end

  private

  def render_json
    service = ErrorTracking::ListIssuesService.new(project, current_user)
    result = service.execute

    if result[:status] == :success
      render json: {
        errors: serialize_errors(result[:issues]),
        external_url: service.external_url
      }
    else
      render json: {
        message: result[:message]
      }, status: :unprocessable_entity
    end
  end

  def set_polling_interval
    Gitlab::PollingInterval.set_header(response, interval: POLLING_INTERVAL)
  end

  def serialize_errors(errors)
    ErrorTracking::ErrorSerializer
      .new(project: project, user: current_user)
      .represent(errors)
  end

  def check_feature_flag!
    render_404 unless Feature.enabled?(:error_tracking, project)
  end

  def push_feature_flag_to_frontend
    push_frontend_feature_flag(:error_tracking, current_user)
  end
end
