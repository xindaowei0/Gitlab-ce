# frozen_string_literal: true

require 'rails'
require 'rspec/mocks'
require 'rspec-parameterized'

require 'gitlab/rspec/all'
require 'gitlab/utils/all'
require 'gitlab/safe_request_store'

require "gitlab/database/load_balancing"

require_relative 'support/database_replica'
require_relative 'support/application_record'

RSpec.configure do |config|
  include StubRails
  include NextInstanceOf

  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.around(:example, :request_store) do |example|
    ::Gitlab::SafeRequestStore.ensure_request_store { example.run }
  end

  config.before(:all) do
    Gitlab::Database::LoadBalancing.configure! do |load_balancing|
      load_balancing.default_pool_size = 20
      load_balancing.base_models = [ActiveRecord::Base, Ci::ApplicationRecord] # TODO support sec? Or abstract away from it?
      load_balancing.all_database_names = %w[main ci]

      load_balancing.base_models.each do |model|
        Gitlab::Database::LoadBalancing::Setup.new(model).setup
      end
    end
  end
end
