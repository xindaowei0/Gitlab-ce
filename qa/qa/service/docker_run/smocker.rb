# frozen_string_literal: true

module QA
  module Service
    module DockerRun
      class Smocker < Base
        DEFAULT_PUBLIC_PORT = 8080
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
          end

          # @param wait [Integer] seconds to wait for server
          # @yieldparam [SmockerApi] the api object ready for interaction
          def init(wait: 10)
            if @container.nil?
              @container = new
              @container.register!
              @container.wait_for_running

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

        def initialize(name: "smocker-service-#{SecureRandom.hex(6)}")
          @image = 'thiht/smocker:0.18.5'
          @name = name

          super()
        end

        def wait_for_running
          Support::Waiter.wait_until(raise_on_failure: false, reload_page: false) do
            running?
          end
        end

        def register!
          return if running?

          command = %W[docker run -d --rm --network #{network} --publish-all]
          command.push(*%W[--name #{name}]) if name
          command << image

          shell command.join(' ')
        end

        def public_port
          @public_port ||= fetch_assigned_host_port(DEFAULT_PUBLIC_PORT).presence || raise(
            "Unable to fetch assigned public port for smocker container #{name}"
          )
        end

        def admin_port
          @admin_port ||= fetch_assigned_host_port(DEFAULT_ADMIN_PORT).presence || raise(
            "Unable to fetch assigned admin port for smocker container #{name}"
          )
        end

        private

        attr_reader :name, :image

        def fetch_assigned_host_port(container_port)
          published_ports.split("\n").find { |line| line.start_with?(container_port.to_s) }.split(':').last.to_i
        end

        # Ports of smocker container
        #
        # @return [String]
        def published_ports
          @published_ports ||= shell("docker port #{name}")
        end
      end
    end
  end
end
