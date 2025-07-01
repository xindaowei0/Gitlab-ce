# frozen_string_literal: true

require 'pathname'
require 'json'

class Patroni

  attr_reader :postgres_port
  def initialize(cluster_name:, node_name:, consul:)
    @cluster_name = cluster_name
    @node_name = node_name
    @consul = consul
    @postgres_port = (15432 + rand(1000))
    @api_port = (15432 + rand(1000))
  end

  def spawn_into(docker_context)
    dockerfile_path = Pathname(__dir__).join('patroni', 'Dockerfile')
    patroni_image = docker_context.build_image("postgres-patroni", dockerfile_path: dockerfile_path)
    docker_context.spawn_container(
      name: @node_name,
      dns: [@consul.name],
      env_vars: { PATRONI_CONFIGURATION: JSON.dump(config_hash) },
      ports: { @postgres_port => @postgres_port, @api_port => @api_port },
      image: patroni_image
    )

    # @consul.register_node(@node_name, address: '127.0.0.1', port: @postgres_port)
    self
  end

  def address
    Gitlab::Database::LoadBalancing::ServiceDiscovery::Address.new('localhost', @postgres_port)
  end

  def config_hash
    {
      scope: @cluster_name,
      name: @node_name,
      restapi: {
        connect_address: "#{@node_name}:#{@api_port}",
        listen: "#{@node_name}:#{@api_port}"
      },
      consul: {
        host: "#{@consul.name}:8500",
        retry_timeout: 30, # Work around consul still booting when patroni starts
        ttl: 30,
        register_service: true
      },
      bootstrap: {
        dcs: {
          ttl: 30,
          loop_wait: 10,
          retry_timeout: 30,
          maximum_lag_on_failover: 1048576,
          postgresql: {
            use_pg_rewind: true,
            parameters: {
              wal_level: "replica",
              hot_standby: "on"
            }
          }
        },
        pg_hba: [
          "host replication replicator 0.0.0.0/0 md5",
          "host all all 0.0.0.0/0 md5"
        ],
        users: {
          replicator: {
            password: "password",
            options: ["replication"]
          }
        }
      },
      postgresql: {
        connect_address: "#{@node_name}:#{@postgres_port}", # We manually register this against localhost:@postgres_port in consul
        listen: "0.0.0.0:#{@postgres_port}",
        data_dir: "/var/lib/postgresql/data",
        authentication: {
          replication: {
            username: "replicator",
            password: "password"
          },
          superuser: {
            username: "postgres",
            password: "password"
          }
        }
      }
    }
  end
end
