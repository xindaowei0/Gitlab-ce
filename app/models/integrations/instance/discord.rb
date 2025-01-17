# frozen_string_literal: true

require "discordrb/webhooks"

module Integrations
  module Instance
    class Discord < Integration
      include Integrations::Base::Discord
    end
  end
end
