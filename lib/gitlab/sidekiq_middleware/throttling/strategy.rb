# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    module Throttling
      module Strategy
        StrategyStruct = Struct.new(:concurrency_operator)

        HardThrottle = StrategyStruct.new(->(limit) { (0.5 * limit).ceil })
        SoftThrottle = StrategyStruct.new(->(limit) { (0.8 * limit).ceil })

        Recover = StrategyStruct.new(->(limit) { min(limit + 1, (limit * 1.1).ceil) })

        # no-op
        None = StrategyStruct.new
      end
    end
  end
end
