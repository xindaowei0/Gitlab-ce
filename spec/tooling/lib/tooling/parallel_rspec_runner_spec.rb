# frozen_string_literal: true

require 'fast_spec_helper'
require 'tempfile'
require 'fileutils'

require_relative '../../../../tooling/lib/tooling/parallel_rspec_runner'

RSpec.describe Tooling::ParallelRSpecRunner, feature_category: :tooling do # rubocop:disable RSpec/SpecFilePathFormat -- parallel_r_spec_runner_spec.rb is too long
  describe '#run' do
    let(:test_dir) { 'spec' }
    let(:node_tests) { %w[01_spec.rb 03_spec.rb] }
    let(:allocator) { instance_double(Knapsack::Allocator, test_dir: test_dir, node_tests: node_tests) }
    let(:allocator_builder) { instance_double(Knapsack::AllocatorBuilder, allocator: allocator) }

    let(:filter_tests) { [] }
    let(:filter_tests_file) { nil }
    let(:filter_tests_file_path) { nil }

    before do
      allow(Knapsack::AllocatorBuilder).to receive(:new).and_return(allocator_builder)
    end

    after do
      if filter_tests_file.respond_to?(:close)
        filter_tests_file.close
        File.unlink(filter_tests_file)
      end
    end

    subject(:runner) do
      described_class.new(filter_tests_file: filter_tests_file_path, rspec_args: rspec_args)
    end

    shared_examples 'runs node tests' do
      let(:rspec_args) { nil }

      before do
        allow(Knapsack.logger).to receive(:info)
      end

      it 'runs rspec with tests allocated for this node' do
        expect(allocator_builder).to receive(:filter_tests=).with(filter_tests)
        expect_command(%W[bundle exec rspec#{rspec_args} --] + node_tests)

        runner.run
      end
    end

    context 'without filter_tests_file option' do
      subject(:runner) { described_class.new(rspec_args: rspec_args) }

      it_behaves_like 'runs node tests'
    end

    context 'given filter tests file' do
      let(:filter_tests_file) do
        Tempfile.create.tap do |f|
          f.write(filter_tests.join(' '))
          f.rewind
        end
      end

      let(:filter_tests_file_path) { filter_tests_file.path }

      context 'when filter_tests_file is empty' do
        it_behaves_like 'runs node tests'
      end

      context 'when filter_tests_file does not exist' do
        let(:filter_tests_file_path) { 'doesnt_exist' }

        it_behaves_like 'runs node tests'
      end

      context 'when filter_tests_file is not empty' do
        let(:filter_tests) { %w[01_spec.rb 02_spec.rb 03_spec.rb] }

        it_behaves_like 'runs node tests'
      end
    end

    context 'with rspec args' do
      let(:rspec_args) { ' --seed 123' }

      it_behaves_like 'runs node tests'
    end

    # rubocop:disable Gitlab/Json -- standard JSON is sufficient
    context 'when KNAPSACK_RSPEC_SUITE_REPORT_PATH set' do
      let(:rspec_args)              { nil }
      let(:master_report_file_name) { 'master-report1.json' }
      let(:master_report) do
        {
          "01_spec.rb" => 65,
          "02_spec.rb" => 60
        }
      end

      let(:master_report_file) do
        Tempfile.open(master_report_file_name) do |f|
          f.write(JSON.dump(master_report))
          f
        end
      end

      let(:expected_report_file_path) do
        "#{File.dirname(master_report_file.path)}/node_specs_expected_duration.json"
      end

      let(:expected_report_content) { JSON.dump({ "01_spec.rb" => 65 }) }

      before do
        stub_env('KNAPSACK_RSPEC_SUITE_REPORT_PATH', master_report_file.path)
        allow(allocator_builder).to receive(:filter_tests=).with(filter_tests)
        allow(runner).to receive(:exec)
      end

      after do
        master_report_file.close
        master_report_file.unlink
      end

      context 'when GITLAB_CI env var is not set' do
        before do
          stub_env('GITLAB_CI', nil)
        end

        it 'does not parse expected rspec report' do
          expected_output = <<~MARKDOWN.chomp
            Running command: bundle exec rspec -- 01_spec.rb 03_spec.rb

          MARKDOWN

          expect(File).not_to receive(:write).with(expected_report_file_path, expected_report_content)

          expect { runner.run }.to output(expected_output).to_stdout
        end
      end

      context 'with GITLAB_CI env var set to true' do
        before do
          stub_env('GITLAB_CI', true)
        end

        it 'parses expected rspec report' do
          expected_output = <<~MARKDOWN.chomp
            Parsing expected rspec suite duration...
            03_spec.rb not found in master report
            RSpec suite is expected to take 1 minute 5 seconds.
            Expected duration for tests:

            {
              "01_spec.rb": 65
            }

            Running command: bundle exec rspec -- 01_spec.rb 03_spec.rb

          MARKDOWN

          expect(File).to receive(:write).with(expected_report_file_path, expected_report_content)

          expect { runner.run }.to output(expected_output).to_stdout
        end
      end
    end
    # rubocop:enable Gitlab/Json

    describe '#log_knapsack_distribution_debug_info' do
      let(:runner) { described_class.new }
      let(:allocator) { instance_double(Knapsack::Allocator) }
      let(:distributor) { instance_double(Knapsack::Distributors::BaseDistributor) }
      let(:all_test_files) { ['spec/models/user_spec.rb', 'spec/models/project_spec.rb'] }
      let(:node_test_files) { ['spec/models/user_spec.rb'] }

      before do
        stub_env('CI', 'true')
        stub_env('CI_NODE_INDEX', '0')
        stub_env('CI_NODE_TOTAL', '2')

        allow(runner).to receive_messages(
          allocator: allocator,
          node_tests: node_test_files,
          filter_tests: []
        )
        allow(allocator).to receive(:instance_variable_get).with(:@distributor).and_return(distributor)
        allow(distributor).to receive(:all_tests).and_return(all_test_files)
      end

      it 'logs knapsack distribution information' do
        expect(Knapsack.logger).to receive(:info).with("=" * 80).exactly(3).times
        expect(Knapsack.logger).to receive(:info).with("KNAPSACK FILE DISTRIBUTION DEBUG")
        expect(Knapsack.logger).to receive(:info).with("CI Node: 0/2")
        expect(Knapsack.logger).to receive(:info).with("Total files discovered by Dir.glob: 2")
        expect(Knapsack.logger).to receive(:info).with("Files assigned to this node: 1")
        expect(Knapsack.logger).to receive(:info).with("Filter tests applied: 0")
        expect(Knapsack.logger).to receive(:info).with("").twice
        expect(Knapsack.logger).to receive(:info).with("First 10 files from Dir.glob (to detect ordering differences):")
        expect(Knapsack.logger).to receive(:info).with("  spec/models/user_spec.rb")
        expect(Knapsack.logger).to receive(:info).with("  spec/models/project_spec.rb")
        expect(Knapsack.logger).to receive(:info).with("Files assigned to this node:")
        expect(Knapsack.logger).to receive(:info).with("  spec/models/user_spec.rb")

        runner.send(:log_knapsack_distribution_debug_info)
      end

      context 'when not in CI' do
        before do
          stub_env('CI', nil)
        end

        it 'does not log anything' do
          expect(Knapsack.logger).not_to receive(:info)

          runner.send(:log_knapsack_distribution_debug_info)
        end
      end

      context 'when an error occurs' do
        before do
          allow(allocator).to receive(:instance_variable_get).and_raise(StandardError, "test error")
        end

        it 'logs the error' do
          expect(Knapsack.logger).to receive(:error).with("Failed to log knapsack debug info: test error")

          runner.send(:log_knapsack_distribution_debug_info)
        end
      end
    end

    def expect_command(cmd)
      expect(runner).to receive(:exec).with(*cmd)
    end
  end
end
