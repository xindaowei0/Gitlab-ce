# frozen_string_literal: true

require "yaml"
require "active_support/core_ext/hash"

module Gitlab
  module Omnibus
    module Deployment
      class Installation
        include Helpers::Shell
        include Helpers::Output

        def initialize(image, configuration:, gitlab_domain:, omnibus_settings:, **args)
          @image = image
          @configuration = configuration
          @gitlab_domain = gitlab_domain
          @docker_client = Docker::Client.new
          @configurator = Configurator.new(omnibus_settings)
        end

        # Perform installation with all the additional setup
        #
        # @return [void]
        def create
          log("Installing '#{image}'", :info, bright: true)
          run_deploy
        rescue Docker::Client::Error => e
          log("Installation failed: #{e.message}", :error)
          exit(1)
        end

        private

        attr_reader :image, :configuration, :gitlab_domain, :docker_client, :configurator

        def run_deploy
          hostname = gitlab_domain || "gitlab.test"
          options = [
            "--hostname", hostname,
            "--publish", "#{configuration[:host_https_port]}:443",
            "--publish", "#{configuration[:host_http_port]}:80",
            "--publish", "#{configuration[:host_ssh_port]}:22",
            "--restart", "always",
            "--shm-size", "256m",
            "--env", "GITLAB_ROOT_PASSWORD=#{configuration[:admin_password]}"
          ]

          docker_client.run_container(
            name: "gitlab",
            image: image,
            options: options
          )
          configurator.inject_configuration("gitlab", docker_client)
          docker_client.wait_for_healthy("gitlab")

          log("Installation successful and app is available at http://#{hostname}", :success, bright: true)
        end
      end
    end
  end
end
