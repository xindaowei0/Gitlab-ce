# frozen_string_literal: true

# Expose a pipeline's job metrics
module Pipeline
  class MetricsEntity < Grape::Entity
    expose :metrics
  end
end
