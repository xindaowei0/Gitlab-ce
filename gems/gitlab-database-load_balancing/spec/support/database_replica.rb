# frozen_string_literal: true

def maintain_load_balancing_config
  old_proxies = {}

  Gitlab::Database::LoadBalancing.base_models.each do |model|
    old_proxies[model] = [model.load_balancer, model.connection, model.sticking, model.connection_db_config]

    config = Gitlab::Database::LoadBalancing::Configuration
               .new(model, [model.connection_db_config.configuration_hash[:host]])

    model.load_balancer = Gitlab::Database::LoadBalancing::LoadBalancer.new(config)
    model.sticking = Gitlab::Database::LoadBalancing::Sticking.new(model.load_balancer)
    model.connection = Gitlab::Database::LoadBalancing::ConnectionProxy.new(model.load_balancer)
  end

  Gitlab::Database::LoadBalancing::SessionMap.clear_session

  yield

  Gitlab::Database::LoadBalancing::SessionMap.clear_session

  old_proxies.each do |model, (load_balancer, connection, sticking, config)|
    model.load_balancer, model.connection, model.sticking = [load_balancer, connection, sticking]
    model.establish_connection(config)
  end
end

RSpec.configure do |config|
  config.around(:each, :database_replica) do |example|
    maintain_load_balancing_config do
      example.run
    end
  end

  config.around(:each, :integration) do |example|
    maintain_load_balancing_config do
      example.run
    end
  end
end


