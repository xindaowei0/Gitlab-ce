# frozen_string_literal: true

require 'fast_spec_helper'
require_relative '../../scripts/failed_tests'

RSpec.describe FailedTests do
  let(:report_file) { 'spec/fixtures/scripts/test_report.json' }
  let(:options) { described_class::DEFAULT_OPTIONS.merge(previous_tests_report_path: report_file) }
  let(:failure_path) { 'path/to/fail_file_spec.rb' }
  let(:other_failure_path) { 'path/to/fail_file_spec_2.rb' }
  let(:file_contents_as_json) do
    {
      'suites' => [
        {
          'failed_count' => 1,
          'name' => 'rspec unit pg16 10/12',
          'test_cases' => [
            {
              'status' => 'failed',
              'file' => failure_path
            }
          ]
        },
        {
          'failed_count' => 1,
          'name' => 'rspec-ee unit pg16',
          'test_cases' => [
            {
              'status' => 'failed',
              'file' => failure_path
            }
          ]
        },
        {
          'failed_count' => 1,
          'name' => 'rspec unit pg17 10/12',
          'test_cases' => [
            {
              'status' => 'failed',
              'file' => other_failure_path
            }
          ]
        }
      ]
    }
  end

  subject { described_class.new(options) }

  describe '#output_failed_tests' do
    context 'with a valid report file' do
      before do
        allow(subject).to receive(:file_contents_as_json).and_return(file_contents_as_json)
      end

      it 'writes the file for the suite' do
        expect(File).to receive(:open)
          .with(File.join(described_class::DEFAULT_OPTIONS[:output_directory], "rspec_failed_tests.txt"), 'w').once
        expect(File).to receive(:open)
        .with(File.join(described_class::DEFAULT_OPTIONS[:output_directory], "rspec_ee_failed_tests.txt"), 'w').once

        subject.output_failed_tests
      end

      context 'when given a valid format' do
        subject { described_class.new(options.merge(format: :json)) }

        it 'writes the file for the suite' do
          expect(File).to receive(:open)
            .with(File.join(described_class::DEFAULT_OPTIONS[:output_directory], "rspec_failed_tests.json"), 'w').once
          expect(File).to receive(:open)
            .with(File.join(described_class::DEFAULT_OPTIONS[:output_directory], "rspec_ee_failed_tests.json"), 'w')
            .once

          subject.output_failed_tests
        end
      end

      context 'when given an invalid format' do
        subject { described_class.new(options.merge(format: :foo)) }

        it 'raises an exception' do
          expect { subject.output_failed_tests }
            .to raise_error '[FailedTests] Unsupported format `foo` (allowed formats: `oneline` and `json`)!'
        end
      end

      describe 'empty report' do
        let(:file_contents_as_json) do
          {}
        end

        it 'does not fail for output files' do
          subject.output_failed_tests
        end

        it 'returns empty results for suite failures' do
          result = subject.failed_cases_for_suite_collection

          expect(result.values.flatten).to be_empty
        end
      end
    end
  end

  describe '#output_all_failed_rspec_tests' do
    context 'with a valid report file' do
      before do
        allow(subject).to receive(:file_contents_as_json).and_return(file_contents_as_json)
      end

      it 'writes a single file with all failed tests' do
        expect(File).to receive(:open)
          .with(File.join(described_class::DEFAULT_OPTIONS[:output_directory], "rspec_all_failed_tests.txt"), 'w').once

        subject.output_all_failed_rspec_tests
      end
    end
  end

  describe 'command line flag behavior' do
    let(:test_report_path) { 'tmp/spec/fixtures/scripts/test_report.json' }
    let(:output_dir) { 'tmp/test_output' }

    before do
      # Create test fixture file
      FileUtils.mkdir_p(File.dirname(test_report_path))
      File.write(test_report_path, file_contents_as_json.to_json)
      FileUtils.mkdir_p(output_dir)
    end

    after do
      FileUtils.rm_rf('tmp/test_output')
      FileUtils.rm_f(test_report_path)
    end

    it 'creates single output file when --single-output flag is used' do
      system("ruby scripts/failed_tests.rb " \
        "--previous-tests-report-path " \
        "#{test_report_path} " \
        "--output-directory #{output_dir} " \
        "--single-output")
      expect(File.exist?(File.join(output_dir, 'rspec_all_failed_tests.txt'))).to be true
      expect(Dir.glob(File.join(output_dir, '*_failed_tests.txt')).count).to eq(1)
    end

    it 'creates categorized output files when --single-output flag is not used' do
      system("ruby scripts/failed_tests.rb " \
        "--previous-tests-report-path #{test_report_path} " \
        "--output-directory #{output_dir}")

      expect(File.exist?(File.join(output_dir, 'rspec_failed_tests.txt'))).to be true
      expect(File.exist?(File.join(output_dir, 'rspec_ee_failed_tests.txt'))).to be true
      expect(File.exist?(File.join(output_dir, 'rspec_all_failed_tests.txt'))).to be false
    end
  end

  describe 'missing report file' do
    subject { described_class.new(options.merge(previous_tests_report_path: 'unknownfile.json')) }

    it 'does not fail for output files' do
      subject.output_failed_tests
    end

    it 'returns empty results for suite failures' do
      result = subject.failed_cases_for_suite_collection

      expect(result.values.flatten).to be_empty
    end
  end
end
