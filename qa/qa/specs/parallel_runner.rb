# frozen_string_literal: true

require "parallel_tests"
require "etc"

module QA
  module Specs
    class ParallelRunner
      class << self
        def run(rspec_args)
          args = [
            "--type", "rspec",
            "-n", ENV["QA_PARALLEL_TEST_COUNT"] || Etc.nprocessors.to_s,
            "--serialize-stdout",
            "--combine-stderr"
          ]

          unless rspec_args.include?('--')
            index = rspec_args.index { |opt| opt.include?("qa/specs/features") }

            rspec_args.insert(index, '--') if index
          end

          args.push("--", *rspec_args) unless rspec_args.empty?

          set_gitlab_url!

          ParallelTests::CLI.new.run(args)
        end

        private

        # Set environment variable for subprocess to be able to access it
        # This is required because address can be set via argument passed to `bin/qa` which will make it unavailable
        #   to processes spawned by `parallel_tests`
        #
        # @return [void]
        def set_gitlab_url!
          return if ENV["QA_GITLAB_URL"]

          ENV["QA_GITLAB_URL"] = Support::GitlabAddress.address_with_port(with_default_port: false)
        end
      end
    end
  end
end
