# frozen_string_literal: true

module Groups
  class ObservabilityController < Groups::ApplicationController
    include Gitlab::Utils::StrongMemoize

    before_action :authenticate_user!
    before_action :authorize_read_observability!

    feature_category :observability
    urgency :low

    VALID_PATHS = %w[
      services
      traces-explorer
      logs/logs-explorer
      metrics-explorer
      infrastructure-monitoring
      dashboard
      messaging-queues
      api-monitoring/explorer
      alerts
      exceptions
      service-map
    ].freeze

    def show
      @signoz_url = ENV['SIGNOZ_URL'] || 'http://localhost:3301/'

      @path = permitted_params[:id] || 'traces-explorer'

      render_404 unless VALID_PATHS.include?(@path)

      render
    end

    private

    def permitted_params
      params.permit(:id)
    end

    def authorize_read_observability!
      # TODO: Remove this once we have a proper policy
      # render_404 unless can?(current_user, :read_observability, :global)

      true
    end
  end
end
