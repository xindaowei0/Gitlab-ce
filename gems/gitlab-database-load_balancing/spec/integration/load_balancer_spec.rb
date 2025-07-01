require 'spec_helper'
require 'net/dns'

RSpec.describe "Load balancer with patroni in docker", :integration do
  include ServiceDiscoveryHelpers
  let(:docker_context) { DockerContext.new }
  let(:consul) { Consul.new.spawn_into(docker_context) }
  let(:cluster_name) { 'patroni-cluster'}
  let!(:nodes) do
    [
      Patroni.new(cluster_name: cluster_name, node_name: 'node1', consul: consul).spawn_into(docker_context),
      Patroni.new(cluster_name: cluster_name, node_name: 'node2', consul: consul).spawn_into(docker_context),
      Patroni.new(cluster_name: cluster_name, node_name: 'node3', consul: consul).spawn_into(docker_context)
    ]
  end

  after(:each) do
    docker_context.teardown_all
  end

  it 'finds the service discovery leader' do
    primary_addresses = lookup_patroni_servers('primary.patroni-cluster.service.consul')
    expect(primary_addresses.size).to eq(1)
    primary_address = primary_addresses.first

    # TODO might be a race here where postgres rarely isn't ready yet
    docker_context.wait_for_postgres_ready(primary_address, 5)
    conn = docker_context.connect_to_postgres(primary_address)
    result = conn.exec('select pg_is_in_recovery() as in_recovery')
    expect(result.ntuples).to eq(1)
    expect(result[0]['in_recovery']).to eq('f')
  end

  context 'with a real load balancer' do

    before do
      connect_model_for_service_discovery(
        ApplicationRecord,
        primary_address: "primary.#{cluster_name}.service.consul",
        replica_address: "replica.#{cluster_name}.service.consul"
      )
    end

    it 'finds the database replicas with service discovery' do
      configured_replicas = ApplicationRecord.load_balancer.host_list.hosts

      replica_addresses = lookup_patroni_servers("replica.#{cluster_name}.service.consul")

      expect(configured_replicas.map(&:address)).to contain_exactly(*replica_addresses)
    end

    it 'finds an extra replica on the second run of service discovery' do
      hosts_before = ApplicationRecord.load_balancer.host_list.hosts
      replica_addresses_before = lookup_patroni_servers("replica.#{cluster_name}.service.consul").map(&:port)
      expect(hosts_before.map(&:port)).to contain_exactly(*replica_addresses_before)

      new_node = Patroni.new(cluster_name: cluster_name, node_name: 'node4', consul: consul).spawn_into(docker_context)

      wait_for_expected_patroni_nodes("#{cluster_name}.service.consul", patroni_nodes: nodes + [new_node])

      ApplicationRecord.load_balancer.service_discovery.perform_service_discovery

      replica_addresses = lookup_patroni_servers("replica.#{cluster_name}.service.consul")

      hosts_after = ApplicationRecord.load_balancer.host_list.hosts
      expect(hosts_after.map(&:address)).to contain_exactly(*replica_addresses)
      expect(hosts_after.map(&:address)).to include(new_node.address)
    end
  end
end
