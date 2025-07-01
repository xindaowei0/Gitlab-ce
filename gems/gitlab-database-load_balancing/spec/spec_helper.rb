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
require_relative 'support/stub_load_balancer_feature_flags'
require_relative 'support/docker'
require_relative 'support/docker/patroni'
require_relative 'support/docker/consul'
require_relative 'support/service_discovery_helpers'


RSpec.configure do |config|
  include StubRails
  include NextInstanceOf
  include StubLoadBalancerFeatureFlags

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

  config.before(:suite, unless: :integration) do
    Gitlab::Database::LoadBalancing.configure! do |load_balancing|
      load_balancing.default_pool_size = 20
      # TODO support sec? Or abstract away from it
      load_balancing.base_models = [ActiveRecord::Base, Ci::ApplicationRecord, Sec::ApplicationRecord]
      load_balancing.all_database_names = %w[main ci sec]

      load_balancing.base_models.each do |model|
        Gitlab::Database::LoadBalancing::Setup.new(model).setup
      end
    end
  end

  config.before(:each, :integration) do
    allow_any_instance_of(Gitlab::Database::LoadBalancing::ServiceDiscovery)
      .to receive(:addresses_from_dns)
            .and_wrap_original do |method, *args|
      wait_time, addresses = method.call(*args)

      # These addresses are within the docker network, but the tests are running outside the docker network.
      # However for every postgres server we forward its db port outside of the docker network
      # So we can just connect to localhost here instead of the inaccessible in-network ip with the same port
      # and the correct database will be accessed based on the unique port
      new_addresses = addresses.map do |address|
        Gitlab::Database::LoadBalancing::ServiceDiscovery::Address.new('localhost', address.port)
      end
      [wait_time, new_addresses]
    end
  end
end
