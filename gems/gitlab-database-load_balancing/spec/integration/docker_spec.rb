require 'spec_helper'
require 'pg'
require 'securerandom'

RSpec.describe 'Docker PostgreSQL Integration', :integration do
  let(:docker_context) { DockerContext.new }
  let(:postgres_port) { 15432 + rand(1000) } # Use a random port to avoid conflicts
  let(:postgres_user) { 'test_user' }
  let(:postgres_password) { 'test_password' }
  let(:postgres_db) { 'test_db' }

  after(:each) do
    # Clean up all containers managed by the context
    docker_context.teardown_all
  end

  describe 'Patroni' do
    let!(:consul) { Consul.new.spawn_into(docker_context) }
    it 'spawns a patroni container' do

      patroni_config = Patroni.new(cluster_name: "patroni-cluster", node_name: "node1", consul: consul)
      patroni_config.spawn_into(docker_context)

      docker_context.wait_for_postgres_ready(patroni_config.address, 10)
    end

    it 'spawns two patroni containers' do
      # The current state of things
      # We can't use all of bridge networking, load balancer outside of container, and this nested dns stuff
      # because the ip addresses end up being different
      # We also have to run dns on port 53 to make it work in the containers resolv.conf so we have to run consul on port
      # 53. I'm against this but don't have a strong reason why.
      # TODO: Try running consul on port 53 with host networking
      # Also consider that this whole setup might be much too complex and it would be better to put the load balancer tests
      # INSIDE the docker network, then instrument them from outside somehow.
      patroni_config_1 = Patroni.new(cluster_name: "patroni-cluster", node_name: "node1", consul: consul)
      patroni_config_1.spawn_into(docker_context)
      patroni_config_2 = Patroni.new(cluster_name: "patroni-cluster", node_name: "node2", consul: consul)
      patroni_config_2.spawn_into(docker_context)

      docker_context.wait_for_postgres_ready(patroni_config_1.address, 10)
      docker_context.wait_for_postgres_ready(patroni_config_2.address, 10)

      conn1 = docker_context.connect_to_postgres(patroni_config_1.address)

      conn1.exec('create table replication_works( id bigint primary key not null );')
      conn1.exec('insert into replication_works(id) values(1);')
      conn1.close
      sleep 1 # Wait for replication to happen, TODO base this on LSNs to happen faster
      conn2 = docker_context.connect_to_postgres(patroni_config_2.address)
      result = conn2.exec('select * from replication_works;')
      expect(result.ntuples).to eq(1)
    end
  end
end
