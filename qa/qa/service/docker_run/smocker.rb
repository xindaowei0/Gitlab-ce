# frozen_string_literal: true

require "socket"

module QA
  module Service
    module DockerRun
      class Smocker < Base
        DEFAULT_SERVER_PORT = 8080
        DEFAULT_ADMIN_PORT = 8081

        private_class_method :new

        class << self
          # Create new instance of smocker container with random name and ports
          #
          # @return [QA::Service::DockerRun::Smocker]
          def create
            container = new
            container.register!
            container.wait_for_running

            container
          rescue StandardError => e
            Runtime::Logger.error("Failed to start smocker container, logs:\n#{container.logs}")
            raise e
          end

          # @param wait [Integer] seconds to wait for server
          # @yieldparam [SmockerApi] the api object ready for interaction
          def init(wait: 10)
            if @container.nil?
              @container = create

              @api = Vendor::Smocker::SmockerApi.new(
                host: @container.host_name,
                public_port: @container.public_port,
                admin_port: @container.admin_port
              )
              @api.wait_for_ready(wait: wait)
            end

            yield @api
          end

          def teardown!
            @container&.remove!
            @container = nil
            @api = nil
          end
        end

        def initialize
          super
          @image = 'thiht/smocker:0.18.5'
          @name = "smocker-service-#{SecureRandom.hex(6)}"
        end

        # Wait for container to be running
        #
        # @return [void]
        def wait_for_running
          Support::Waiter.wait_until(max_duration: 10, reload_page: false) do
            running?
          end
        end

        private

        def server_env_var
          "SMOCKER_MOCK_SERVER_LISTEN_PORT"
        end

        def admin_env_var
          "SMOCKER_CONFIG_LISTEN_PORT"
        end
      end
    end
  end
end
