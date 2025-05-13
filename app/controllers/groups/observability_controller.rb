# frozen_string_literal: true

module Groups
  class ObservabilityController < Groups::ApplicationController
    ObservabilityData = Data.define(:signoz_url, :path, :auth_tokens, :title) do
      def to_h
        super.merge({ auth_tokens: auth_tokens.transform_keys { |key| key.to_s.underscore } })
      end
    end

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
      path = permitted_params[:id]
      return render_404 unless VALID_PATHS.include?(path)

      @data = ObservabilityData.new(
        signoz_url: ENV['SIGNOZ_URL'],
        path: path,
        auth_tokens: JSONWebToken::SignozToken.generate_tokens,
        title: "Observability"
      )

      render
    end

    private

    def permitted_params
      params.permit(:id)
    end

    def authorize_read_observability!
      render_404 unless ::Feature.enabled?(:observability_sass_features, group)
    end
  end
end
