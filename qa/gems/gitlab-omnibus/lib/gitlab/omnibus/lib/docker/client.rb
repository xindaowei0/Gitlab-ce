# frozen_string_literal: true
require 'tempfile'

module Gitlab
  module Omnibus
    module Docker
      class Client
        include Helpers::Shell
        include Helpers::Output

        # Error raised by docker client class
        Error = Class.new(StandardError)

        def initialize

        end

        def check_health_status(container_name)
          status = execute_shell([
            "docker", "inspect", "--format='{{.State.Health.Status}}'", container_name
          ]).strip

          status.include?("healthy")
        end

        def run_container(name:, image:, options: [])
          execute_shell([
            "docker", "run", "--detach",
            "--name", name,
            *options,
            image
          ])
        end

        def wait_for_healthy(container_name, timeout: 300)
          log("Waiting for #{container_name} to become healthy...", :info)
          start_time = Time.now

          loop do
            if check_health_status(container_name)
              log("\n#{container_name} is now healthy!", :success)
              break
            elsif Time.now - start_time > timeout
              log("\nTimeout reached: #{container_name} did not become healthy within #{timeout} seconds.", :error)
              break
            else
              print "."
              sleep(10)
            end
          end
        end

        def copy_to_container(container_name, destination_path, content)
          Tempfile.create do |file|
            file.write(content)
            file.flush
            execute_shell([
              "docker", "cp", file.path, "#{container_name}:#{destination_path}"
            ])
          end
        end

        def execute_in_container(container_name, command)
          execute_shell([
            "docker", "exec", container_name, *command
          ])
        end

        def attach(container_name, &block)
          execute_shell(["docker", "attach", "--sig-proxy=false", container_name], &block)
        end
      end
    end
  end
end
