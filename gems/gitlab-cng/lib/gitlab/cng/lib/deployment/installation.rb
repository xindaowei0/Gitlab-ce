# frozen_string_literal: true

module Gitlab
  module Cng
    module Deployment
      class Installation
        include Helpers::Output

        def initialize(name, configuration:, namespace:, ci:, set: [])
          @name = name
          @configuration = configuration
          @namespace = namespace
          @ci = ci
          @set = set
        end

        # Perform deployment with all the additional setup
        #
        # @return [void]
        def create
          log("Creating CNG deployment '#{name}' using '#{configuration}' configuration", :info)
          run_pre_deploy_setup
        end

        private

        attr_reader :name, :configuration, :namespace, :ci, :set
        alias_method :cli_values, :set

        # Configuration class instance
        #
        # @return [Configuration::Base]
        def config_instance
          @config_instance ||= Configurations.const_get(configuration.capitalize, false).new(namespace)
        end

        def run_pre_deploy_setup
          Helpers::Spinner.spin("Running pre-deployment setup", print_block_output: true) do
            config_instance.run_pre_deployment_setup
          end
        end

        def run_post_deploy_setup
          Helpers::Spinner.spin("Running post-deployment setup", print_block_output: true) do
            config_instance.run_pre_deployment_setup
          end
        end
      end
    end
  end
end
