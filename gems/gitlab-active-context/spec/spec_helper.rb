# frozen_string_literal: true

require "active_context"
require 'logger'
require 'active_support/all'
require 'active_support/core_ext/module/delegation'
require 'elasticsearch-ruby'
require 'opensearch'
require 'aws-sdk-core'

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.around(:example, :elasticsearch) do |example|
    elastic = {
      es1: {
        adapter: 'elasticsearch',
        prefix: 'gitlab',
        options: { elastisearch_url: 'http://localhost:9200' }
      }
    }

    ActiveContext.configure do |config|
      config.databases = elastic
    end

    example.run

    ActiveContext.configure {}
  end
end
