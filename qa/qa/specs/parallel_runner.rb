# frozen_string_literal: true

require "parallel_tests"
require "etc"
require "concurrent"

module QA
  module Specs
    class ParallelRunner
      using Rainbow

      class << self
        def run(rspec_args)
          args = [
            "--type", "rspec",
            "-n", ENV["QA_PARALLEL_TEST_COUNT"] || Concurrent.physical_processor_count.to_s,
            "--serialize-stdout",
            "--combine-stderr"
          ]

          unless rspec_args.include?('--')
            index = rspec_args.index { |opt| opt.include?("qa/specs/features") }

            rspec_args.insert(index, '--') if index
          end

          args.push("--", *rspec_args) unless rspec_args.empty?

          Runtime::Logger.info("Triggering tests using parallel runner!".bold)
          set_environment!
          perform_global_setup!

          ParallelTests::CLI.new.run(args)
        end

        private

        # Run global setup steps
        #
        # @return [void]
        def perform_global_setup!
          Runtime::Browser.configure!
          Runtime::Release.perform_before_hooks
        end

        # Set environment variables for parallel processes
        #
        # @return [void]
        def set_environment!
          # explicitly disable knapsack for parallel subprocesses
          # knapsack is not designed to have multiple rspec runs within same CI node and will not work correctly
          ENV.store("NO_KNAPSACK", "true")
          # add ability for tests to detect they are running in parallel process
          ENV.store("QA_PARALLEL_RUN", "true")

          return if ENV["QA_GITLAB_URL"].present?

          # Set gitlab url environment variable for subprocess to be able to access it
          # This is required because address can be set via argument passed to `bin/qa` which will make it unavailable
          #   to processes spawned by `parallel_tests`
          Support::GitlabAddress.define_gitlab_address_attribute!
          ENV.store("QA_GITLAB_URL", Support::GitlabAddress.address_with_port(with_default_port: false))
        end
      end
    end
  end
end
