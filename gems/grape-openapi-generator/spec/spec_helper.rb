require 'rspec'
require 'grape'
require 'active_support/core_ext/string'

# Load the gem
require_relative '../lib/grape_openapi_generator'

# Load test fixtures
require_relative 'fixtures/sample_entities'
require_relative 'fixtures/endpoints/audit_events'
require_relative 'fixtures/entities/audit_event'

RSpec.configure do |config|
  config.order = :random

  # Seed global randomization in this process using the `--seed` CLI option
  Kernel.srand config.seed
end
