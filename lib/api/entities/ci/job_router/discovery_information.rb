# frozen_string_literal: true

module API
  module Entities
    module Ci
      module JobRouter
        class DiscoveryInformation < Grape::Entity
          expose :server_url, documentation: { type: 'string', example: 'wss://kas.example.com' }
        end
      end
    end
  end
end
