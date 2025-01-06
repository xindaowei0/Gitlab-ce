# frozen_string_literal: true

module QA
  module Specs
    class KnapsackRunner
      class << self
        def run(args, rspec_paths, example_data, parallel: false)
          # set knapsack test file pattern based on specific paths passed to rspec
          test_pattern = "{#{rspec_paths.join(',')}}"

          knapsack_reporter = Support::KnapsackReport.new(test_pattern: test_pattern)
          knapsack_reporter.configure!
          report = knapsack_reporter.create_local_report!(example_data)

          allocator = Knapsack::AllocatorBuilder.new(Knapsack::Adapters::RSpecAdapter).allocator

          Knapsack.logger.info '==== Knapsack specs to execute ====='
          Knapsack.logger.info 'Report specs:'
          Knapsack.logger.info allocator.report_node_tests
          Knapsack.logger.info 'Leftover specs:'
          Knapsack.logger.info allocator.leftover_node_tests

          return ParallelRunner.run(args, allocator.node_tests, report) if parallel

          status = RSpec::Core::Runner.run([*args, '--', *allocator.node_tests])
          yield status if block_given?
          status
        end
      end
    end
  end
end
