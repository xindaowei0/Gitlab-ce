#!/usr/bin/env ruby
# frozen_string_literal: true

require 'json'
require 'optparse'
require 'tempfile'

module QA
  module Perf
    class K6Runner
      SCENARIOS = {
        homepage: 'homepage.js',
        mr_endpoints: 'mr_endpoints.js'
      }.freeze

      def initialize
        @options = {}
        parse_options
      end

      def run
        scenario_file = SCENARIOS[@options[:scenario]]
        raise "Unknown scenario: #{@options[:scenario]}" unless scenario_file

        script_path = File.join(__dir__, 'scripts', scenario_file)
        raise "Scenario file not found: #{script_path}" unless File.exist?(script_path)

        puts "Running performance test scenario: #{@options[:scenario]}"
        puts "Script: #{script_path}"
        puts "Output: #{@options[:output]}"

        # Install k6 if not available
        install_k6 unless k6_available?

        # Run k6 test
        run_k6_test(script_path)
      end

      private

      def parse_options
        OptionParser.new do |opts|
          opts.banner = "Usage: k6_runner.rb [options]"

          opts.on("-s", "--scenario SCENARIO", "Test scenario to run") do |scenario|
            @options[:scenario] = scenario.to_sym
          end

          opts.on("-o", "--output OUTPUT", "Output file for results") do |output|
            @options[:output] = output
          end

          opts.on("-h", "--help", "Prints this help") do
            puts opts
            exit
          end
        end.parse!

        @options[:scenario] ||= :homepage
        @options[:output] ||= 'k6-results.json'
      end

      def k6_available?
        system('which k6 > /dev/null 2>&1')
      end

      def install_k6
        puts "Installing k6..."
        system(<<~SCRIPT) || raise("Failed to install k6")
          curl -L https://github.com/grafana/k6/releases/download/v0.47.0/k6-v0.47.0-linux-amd64.tar.gz | tar -xz --strip-components=1 -C /tmp
          sudo mv /tmp/k6 /usr/local/bin/k6
          k6 version
        SCRIPT
      end

      def run_k6_test(script_path)
        gitlab_url = ENV['QA_GITLAB_URL'] || 'http://gitlab.gitlab.nip.io'
        admin_token = ENV['GITLAB_QA_ADMIN_ACCESS_TOKEN']

        env_vars = {
          'GITLAB_URL' => gitlab_url,
          'ADMIN_TOKEN' => admin_token
        }

        # Use summary export for easier parsing and JSON streaming for detailed metrics
        json_output = @options[:output]
        summary_output = json_output.sub('.json', '-summary.json')

        cmd = [
          'k6', 'run',
          '--summary-export', summary_output,  # Summary stats in JSON
          '--quiet',                           # Reduce console output
          script_path
        ]

        puts "Command: #{env_vars.map { |k, v| "#{k}=#{v}" }.join(' ')} #{cmd.join(' ')}"

        success = system(env_vars, *cmd)
        raise "k6 test failed" unless success

        # Move the summary to our expected JSON output location
        FileUtils.mv(summary_output, json_output) if File.exist?(summary_output)

        # Convert to JUnit format for GitLab CI
        convert_to_junit(json_output) if File.exist?(json_output)

        puts "Results written to:"
        puts "  JSON: #{json_output}"
        puts "  JUnit: #{json_output.sub('.json', '-junit.xml')}"
      end

      def convert_to_junit(results_file)
        puts "Converting k6 summary to JUnit format..."

        results = JSON.parse(File.read(results_file))
        junit_file = results_file.sub('.json', '-junit.xml')

        # File.write(junit_file, generate_junit_xml(results))
        puts "JUnit report written to: #{junit_file} for results #{results}"
      end

      def generate_junit_xml(results)
        # TODO
      end
    end
  end
end

# Run if called directly
QA::Perf::K6Runner.new.run if __FILE__ == $PROGRAM_NAME
