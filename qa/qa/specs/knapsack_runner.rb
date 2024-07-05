# frozen_string_literal: true

require 'open3'

module QA
  module Specs
    class KnapsackRunner
      def self.run(args, parallel: false)
        QA::Support::KnapsackReport.configure!

        allocator = Knapsack::AllocatorBuilder.new(Knapsack::Adapters::RSpecAdapter).allocator

        Knapsack.logger.info '==== Knapsack specs to execute ====='
        Knapsack.logger.info 'Report specs:'
        Knapsack.logger.info allocator.report_node_tests
        Knapsack.logger.info 'Leftover specs:'
        Knapsack.logger.info allocator.leftover_node_tests

        if parallel
          run_parallel(args, allocator.node_tests)
        else
          status = RSpec::Core::Runner.run([*args, '--', *allocator.node_tests])
          yield status if block_given?
          status
        end
      end

      def self.run_parallel(args, tests)
        env = {}
        Runtime::Env::ENV_VARIABLES.each_key do |key|
          env[key] = ENV[key] if ENV[key]
        end
        env['QA_RUNTIME_SCENARIO_ATTRIBUTES'] = Runtime::Scenario.attributes.to_json

        cmd = [
          'bundle', 'exec', 'parallel_rspec',
          '-n', 6.to_s,
          '--combine-stderr',
          '--serialize-stdout',
          '--'
        ] + args + ['--'] + tests

        ::Open3.popen2e(env, *cmd) do |_stdin, out, wait|
          out.each { |line| puts line }

          exit wait.value.exitstatus
        end
      end
    end
  end
end
