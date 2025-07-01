# frozen_string_literal: true

require 'pg'
require 'securerandom'
require 'digest'
require 'pathname'
require 'json'

# DockerContext manages Docker containers for integration testing
class DockerContext
  attr_reader :containers, :network_name

  def initialize
    @containers = []
    @network_name = "gitlab_lb_test_#{SecureRandom.hex(4)}"

    unless system('docker --version > /dev/null 2>&1')
      raise 'Docker is not available'
    end

    spawn_network
  end

  # Builds a docker image for the specified dockerfile if it does not already exist locally
  # Tags the image based on the sha256 of the dockerfile so that images are rebuilt if the dockerfile changes
  # @return the name/tag combo for the image in name:tag format
  def build_image(name, dockerfile_path:)
    dockerfile_path = Pathname(dockerfile_path).expand_path
    dockerfile_sha = Digest::SHA256.file(dockerfile_path.to_s).hexdigest[0, 12]
    tag = "sha256-#{dockerfile_sha}"

    name_and_tag = "#{name}:#{tag}"

    # Only rebuild if not already built
    return name_and_tag if system("docker image inspect #{name_and_tag} 2>&1 > /dev/null")

    system("docker build -t #{name_and_tag} #{dockerfile_path.dirname.to_s}")

    name_and_tag
  end

  def spawn_network
    shell_command = [
      'docker', 'network', 'create', @network_name
    ]

    unless system(*shell_command)
      raise "Failed to create docker network #{@network_name}"
    end
  end

  def spawn_container(name:, env_vars: {}, ports: {}, dns: [], image:, command: nil, rm: true)
    env_var_args = env_vars.map { |k, v| ['-e', "#{k}='#{v}'"] }.flatten

    port_args = ports.map { |k, v| ['-p', "#{k}:#{v}"] }.flatten

    dns_args = if dns.any?
                 dns_container_ips = dns.map do |container_name|
                   container_info = inspect_container(container_name)
                   container_info.dig(0, 'NetworkSettings', 'Networks', @network_name, 'IPAddress')
                 end
                 ['--dns', *dns_container_ips]
               else
                 []
               end

    shell_command = [
      'docker', 'run', ('--rm' if rm), '--name', name, '-d',
      '--network', @network_name,
      *dns_args,
      *env_var_args,
      *port_args,
      image,
      *command
    ]

    unless system(shell_command.join(' ')) # running as one sting fixes quoting problems with json env var values
      raise "Failed to start container #{name}"
    end
    @containers << name
  end

  # Spawn a new PostgreSQL container with the given configuration
  def spawn_postgres(config = {})
    container_name = config[:name] || "gitlab_lb_test_#{SecureRandom.hex(4)}"
    port = config[:port] || (15432 + rand(1000))
    user = config[:user] || 'test_user'
    password = config[:password] || 'test_password'
    database = config[:database] || 'test_db'
    image = config[:image] || 'postgres:17'
    wait_timeout = config[:wait_timeout] || 30

    spawn_container(
      name: container_name,
      env_vars: {
        POSTGRES_USER: user,
        POSTGRES_PASSWORD: password,
        POSTGRES_DB: database,
      },
      ports: { port => 5432 },
      image: image
    )

    container_info = {
      name: container_name,
      port: port,
      user: user,
      password: password,
      database: database,
      host: 'localhost'
    }

    wait_for_postgres_ready(container_info, wait_timeout)
    container_info
  end

  # Check if a container is running
  def container_running?(container_name)
    container_status = `docker ps --filter "name=#{container_name}" --format "{{.Status}}"`.strip
    !container_status.empty? && container_status.include?('Up')
  end

  # Tear down all containers managed by this context
  def teardown_all
    return if @containers.empty?

    puts "Tearing down #{@containers.size} containers"
    @containers.each do |container|
      puts "Stopping container: #{container}"
      system("docker kill #{container} > /dev/null 2>&1")
    end
    @containers.clear

    system("docker network rm #{@network_name}")
  end

  def inspect_container(container)
    JSON.parse(`docker inspect #{container}`)
  end

  def inspect_network
    JSON.parse(`docker network inspect #{@network_name}`)
  end

  def network_gateway_ip
    inspect_network.dig(0, 'IPAM', 'Config', 0, 'Gateway')
  end

  # Create a connection to a PostgreSQL container
  def connect_to_postgres(address)
    PG.connect(
      host: address.hostname,
      port: address.port,
      user: 'postgres',
      password: 'password',
      dbname: 'postgres'
    )
  end

  # Test if a PostgreSQL container is ready to accept connections
  def postgres_ready?(address)
    conn = connect_to_postgres(address)
    result = conn.exec('SELECT 1')
    conn.close
    result.ntuples == 1
  rescue PG::Error
    false
  end


  # Wait for PostgreSQL container to be ready
  def wait_for_postgres_ready(address, timeout)

    timeout.times do
      if postgres_ready?(address)
        return
      end
      sleep 1
    end

    raise "PostgreSQL container failed to become ready within #{timeout} seconds"
  end
end
