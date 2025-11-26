# frozen_string_literal: true

module Gitlab
  module Database
    module Aggregation
      class Request
        attr_reader :metrics, :dimensions, :order, :filters

        def initialize(metrics:, dimensions: [], order: [], filters: [])
          @metrics = metrics
          @dimensions = dimensions || []
          @order = order || []
          @filters = filters || []
        end
      end
    end
  end
end
