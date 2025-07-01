# frozen_string_literal: true

module ServiceDiscoveryHelpers
  def lookup_patroni_servers(address, nameserver: '127.0.0.1', port: 8600, timeout: 10.seconds)

    resolver = Net::DNS::Resolver.new(
      nameservers: nameserver,
      port: port,
      use_tcp: true # Work around udp from consul not forwarding
    )

    consul_boot_deadline = timeout.from_now
    while consul_boot_deadline.future?
      begin
        response = resolver.search(address, Net::DNS::SRV)
      rescue Errno::ECONNREFUSED # Happens when consul isn't booted
        next
      end
      break if response.answer.any?
      sleep 0.1
    end

    raise "Failed to lookup patroni servers for #{address}" unless response.answer.any?

    srv_resolver = Gitlab::Database::LoadBalancing::SrvResolver.new(resolver, response.additional)

    response.answer.map do |r|
      address = srv_resolver.address_for(r.host.to_s)
      raise "Cannot resolve host #{r.host.to_s}" if address.nil?
      Gitlab::Database::LoadBalancing::ServiceDiscovery::Address.new('localhost', r.port)
    end
  end

  def connect_model_for_service_discovery(model, primary_address:, replica_address:)
    primary_ip = lookup_patroni_servers(primary_address).first

    # Hack - make sure that patroni replicas are done registering with consul before we connect
    # Otherwise service discovery races against the registration, and we might get an empty replica list
    lookup_patroni_servers(replica_address)

    model.establish_connection(
      adapter: 'postgresql',
      database: 'postgres',
      host: primary_ip.hostname,
      port: primary_ip.port,
      username: 'postgres',
      password: 'password',
      load_balancing: {
        discover: {
          nameserver: '127.0.0.1',
          port: 8600,
          record: replica_address,
          record_type: 'SRV',
          use_tcp: true # TODO fix consul not forwarding udp port with docker host networking
        }
      }
    )

    Gitlab::Database::LoadBalancing::Setup.new(model, start_service_discovery: false).setup
  end

  def wait_for_expected_patroni_nodes(address, nameserver: '127.0.0.1', patroni_nodes:, timeout: 10.seconds)
    expected_ports = patroni_nodes.map(&:postgres_port).sort
    deadline = timeout.from_now
    loop do
      found_servers = lookup_patroni_servers(address, nameserver: nameserver, timeout: (deadline - Time.current).seconds)
      found_ports = found_servers.map(&:port).sort
      break if expected_ports == found_ports
      raise "Patroni replicas did not settle to expected state in time" unless deadline.future?
    end
  end
end
