# frozen_string_literal: true

module Integrations
  module Instance
    class Discord < ::Integrations::Discord
      include InstanceIntegration
    end
  end
end
