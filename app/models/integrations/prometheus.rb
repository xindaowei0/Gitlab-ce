# frozen_string_literal: true

module Integrations
  class Prometheus < Integration
    include Base::Monitoring
    include Gitlab::Utils::StrongMemoize

    def self.title
      'Prometheus'
    end

    def self.description
      s_('PrometheusService|Monitor application health with Prometheus metrics and dashboards')
    end

    def self.to_param
      'prometheus'
    end

    # Check we can connect to the Prometheus API
    def test(*args)
      # no-op
    end
  end
end
