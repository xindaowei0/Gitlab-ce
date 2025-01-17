# frozen_string_literal: true

require "discordrb/webhooks"

module Integrations
  class Discord < Integration
    include Integrations::Base::Discord
  end
end
