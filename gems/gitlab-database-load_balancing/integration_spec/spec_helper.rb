# frozen_string_literal: true

require_relative 'support/docker'
require_relative 'support/docker/patroni'
require_relative 'support/docker/consul'
require_relative 'support/service_discovery_helpers'
require 'rails'


require 'gitlab/database/load_balancing'
RSpec.configure do |config|
end
