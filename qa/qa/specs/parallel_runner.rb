# frozen_string_literal: true

require "parallel_tests"
require "etc"
require "concurrent"

module QA
  module Specs
    class ParallelRunner
      using Rainbow

      class << self
        def run(run_args)
          args = [
            "--type", "rspec",
            "-n", Runtime::Env.parallel_run_count || Concurrent.physical_processor_count.to_s,
            "--serialize-stdout",
            "--combine-stderr",
            "--first-is-1"
          ]

          if run_args.any?
            specs = run_args.select { |opt| opt.include?("qa/specs/features") }
            rspec_args = run_args - ["--"] - specs

            # parallel tests requires passing explicit specs last and separated by '--'
            args.push("--", *rspec_args)
            args.push("--", *specs) unless specs.empty?
          end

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
          # parallel spawns tests using 'bundle exec rspec' command,
          # so knapsack adapter binding in spec_helper needs to be skipped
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
