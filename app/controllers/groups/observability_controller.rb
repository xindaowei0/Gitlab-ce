# frozen_string_literal: true

module Groups
  class ObservabilityController < Groups::ApplicationController
    include Gitlab::Utils::StrongMemoize

    ObservabilityData = Data.define(:signoz_url, :path, :auth_tokens, :title) do
      def to_h
        super.merge({ auth_tokens: auth_tokens.transform_keys { |key| key.to_s.underscore } })
      end
    end

    before_action :authenticate_user!
    before_action :authorize_read_observability!

    feature_category :observability
    urgency :low

    VALID_PATHS = {
      'services' => 'Services',
      'traces-explorer' => 'Traces Explorer',
      'logs/logs-explorer' => 'Logs Explorer',
      'metrics-explorer' => 'Metrics Explorer',
      'infrastructure-monitoring' => 'Infrastructure Monitoring',
      'dashboard' => 'Dashboard',
      'messaging-queues' => 'Messaging Queues',
      'api-monitoring/explorer' => 'API Monitoring',
      'alerts' => 'Alerts',
      'exceptions' => 'Exceptions',
      'service-map' => 'Service Map'
    }.freeze

    def show
      path = permitted_params[:id] || 'traces-explorer'
      render_404 unless VALID_PATHS.include?(path)

      @data = ObservabilityData.new(
        signoz_url: ::Settings.gitlab.signoz_url,
        path: path,
        auth_tokens: JSONWebToken::SignozToken.generate_tokens,
        title: VALID_PATHS[path])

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
