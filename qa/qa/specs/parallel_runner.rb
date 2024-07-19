# frozen_string_literal: true

require "parallel_tests"
require "etc"

module QA
  module Specs
    class ParallelRunner
      class << self
        def run(rspec_args)
          used_processes = Runtime::Env.parallel_processes || Etc.nprocessors

          args = [
            "--type", "rspec",
            "-n", used_processes.to_s,
            "--serialize-stdout",
            '--first-is-1',
            "--combine-stderr"
          ]

          unless rspec_args.include?('--')
            index = rspec_args.index { |opt| opt.include?("qa/specs/features") }

            rspec_args.insert(index, '--') if index
          end

          args.push("--", *rspec_args) unless rspec_args.empty?

          ENV.store("NO_KNAPSACK", "true")

          ParallelTests::CLI.new.run(args)
        end
      end
    end
  end
end
