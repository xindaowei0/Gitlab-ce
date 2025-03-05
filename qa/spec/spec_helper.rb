# frozen_string_literal: true

if ARGV.empty? || ARGV.any? { |file| file.include?('qa/specs') }
  require_relative '../qa/specs/spec_helper'
  return
end

# Silence logger output for tests and disable colorization
ENV["QA_LOG_LEVEL"] = "FATAL"
ENV["COLORIZED_LOGS"] = "false"

require_relative '../qa'

require_relative 'scenario_shared_examples'
require_relative('../../jh/qa/spec/spec_helper') if GitlabEdition.jh?

RSpec.configure do |config|
  config.order = :random
  Kernel.srand config.seed

  config.profile_examples = 10

  config.expect_with :rspec do |expectations|
    expectations.max_formatted_output_length = nil
  end
end
