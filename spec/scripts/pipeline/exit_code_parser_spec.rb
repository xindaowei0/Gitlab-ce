# frozen_string_literal: true

require 'fast_spec_helper'
require 'tempfile'

require_relative '../../../scripts/pipeline/exit_code_parser'
require_relative '../../../scripts/pipeline/exit_code_slack_notifier'

RSpec.describe ExitCodeParser, feature_category: :tooling do
  let(:file_reader) { instance_double(ExitCodeParser::FileReader) }
  let(:file_name) { 'test_file.log' }
  let(:mock_slack_notifier) { instance_double(ExitCodeSlackNotifier) }
  let(:logger) { instance_double(Logger, info: nil, error: nil) }

  subject(:parser) do
    described_class.new(
      logger: logger,
      file_reader: file_reader,
      slack_notifier: mock_slack_notifier
    )
  end

  describe '#initialize' do
    it 'creates default logger, file_reader and slack_notifier when not provided' do
      parser = described_class.new

      expect(parser.logger).to be(StdoutLogger)
      expect(parser.file_reader).to be_a(ExitCodeParser::FileReader)
      expect(parser.slack_notifier).to be_a(ExitCodeSlackNotifier)
    end
  end

  describe '#find_custom_exit_code' do
    context 'when exit code is 0' do
      it 'returns 0 immediately without checking the trace file' do
        expect(file_reader).not_to receive(:read)
        expect(parser.find_custom_exit_code(0, 'any_file.log')).to eq(0)
      end
    end

    context 'when trace file cannot be read' do
      before do
        allow(file_reader).to receive(:read).and_raise(Errno::ENOENT, 'File not found')
      end

      it 'returns the original exit code' do
        expect(parser.find_custom_exit_code(1, 'non_existent_file.log')).to eq(1)
      end
    end

    context 'when trace file is nil' do
      it 'returns the original exit code' do
        expect(parser.find_custom_exit_code(1, nil)).to eq(1)
      end
    end

    context 'when initial exit_code is 0' do
      before do
        allow(file_reader).to receive(:read).with(file_name).and_return('gitaly spawn failed')
      end

      it 'returns the original exit code' do
        expect(parser.find_custom_exit_code(0, file_name)).to eq(0)
      end
    end

    context 'when trace content contains error patterns' do
      before do
        allow(mock_slack_notifier).to receive(:notify)
        stub_env('CI_SLACK_WEBHOOK_URL', 'https://hooks.slack.com/services/xxx/yyy/zzz')
      end

      # Test each error pattern with case variations to ensure case-insensitive matching
      {
        'network connection error' => {
          content: 'FAILED to Connect to 127.0.0.1: Connection refused',
          expected_code: 110
        },
        'disk space error' => {
          content: 'Error: NO SPACE LEFT ON DEVICE',
          expected_code: 111
        },
        'artifact transit error' => {
          content: 'ERROR: downloading artifacts from coordinator',
          expected_code: 160
        },
        '5XX error' => {
          content: 'Received 502 BAD GATEWAY from server',
          expected_code: 161
        },
        'gitaly spawn failure' => {
          content: 'Error: GITALY SPAWN FAILED',
          expected_code: 162
        },
        'RSpec timeout' => {
          content: 'RSPEC suite is exceeding the 80 minute limit and is forced to exit with error',
          expected_code: 163
        },
        'Redis cluster error' => {
          content: 'Redis Client could NOT fetch cluster information: Connection refused',
          expected_code: 164
        },
        'segmentation fault' => {
          content: 'Program terminated with SEGMENTATION FAULT',
          expected_code: 165
        },
        'file exists error' => {
          content: 'Error: EEXIST: FILE ALREADY EXISTS',
          expected_code: 166
        },
        'GitLab overload' => {
          content: 'FATAL: remote error: GitLab is currently unable to handle this request due to load',
          expected_code: 167
        },
        'GRPC resource exhausted' => {
          content: 'Error: GRPC::ResourceExhausted',
          expected_code: 168
        },
        'query limiting threshold exceeded' => {
          content: 'GITLAB::QueryLimiting::Transaction::ThresholdExceededError',
          expected_code: 169
        },
        'write protected table' => {
          content: 'Error: table IS WRITE PROTECTED within this Gitlab database',
          expected_code: 170
        }
      }.each do |error_type, data|
        it "detects #{error_type} and returns code #{data[:expected_code]}" do
          allow(file_reader).to receive(:read).with(file_name).and_return(data[:content])
          expect(parser.find_custom_exit_code(1, file_name)).to eq(data[:expected_code])
          expect(mock_slack_notifier).to have_received(:notify).with(
            exit_code: data[:expected_code],
            alert_reason: ExitCodeParser::ALERT_REASONS[data[:expected_code]]
          )
        end
      end

      context 'when CI_SLACK_WEBHOOK_URL is not set' do
        before do
          stub_env('CI_SLACK_WEBHOOK_URL', nil)
          allow(file_reader).to receive(:read).with(file_name).and_return('Error: no space left on device')
        end

        it 'does not send Slack notification' do
          expect(mock_slack_notifier).not_to receive(:notify)
        end
      end

      context 'when CI_SLACK_WEBHOOK_URL is set' do
        before do
          stub_env('CI_SLACK_WEBHOOK_URL', 'https://hooks.slack.com/services/xxx/yyy/zzz')
          allow(file_reader).to receive(:read).with(file_name).and_return('Error: no space left on device')
        end

        it 'sends Slack notification' do
          expect(mock_slack_notifier).to receive(:notify).with(
            exit_code: 111,
            alert_reason: ExitCodeParser::ALERT_REASONS[111]
          )

          expect(parser.find_custom_exit_code(1, file_name)).to eq(111)
        end
      end
    end

    context 'when trace content does not match any pattern' do
      it 'returns the original exit code' do
        allow(file_reader).to receive(:read).with(file_name).and_return('Some random content')
        expect(parser.find_custom_exit_code(42, file_name)).to eq(42)
      end
    end

    context 'when trace contains test descriptions' do
      let(:file_content) { "exception_class: OpenSSL::SSL::SSLError" }

      before do
        allow(file_reader).to receive(:read).with(file_name).and_return(file_content)
      end

      context 'with non-RSpec output' do
        it 'parses OpenSSL message and returns custom exit code' do
          allow(mock_slack_notifier).to receive(:notify)
          expect(parser.find_custom_exit_code(1, file_name)).to eq(110)
        end
      end

      context 'with RSpec test description includes OpenSSL error`' do
        let(:file_content) do
          <<~CONTENT
            Running RSpec tests..
            exception_class: OpenSSL::SSL::SSLError

            Finished in 10.72 seconds
          CONTENT
        end

        it 'ignores this pattern and returns original exit code' do
          expect(parser.find_custom_exit_code(1, file_name)).to eq(1)
        end
      end

      context 'with RSpec test description including `segmentation fault`' do
        let(:file_content) do
          <<~CONTENT
            Running RSpec tests..
            detects segmentation fault and returns code 165

            Finished in 10.72 seconds
          CONTENT
        end

        it 'ignores this pattern and returns original exit code' do
          expect(parser.find_custom_exit_code(1, file_name)).to eq(1)
        end
      end
    end
  end

  describe ExitCodeParser::FileReader do
    subject(:reader) { described_class.new }

    describe '#read' do
      context 'when file exists' do
        let(:temp_file) { Tempfile.new('test_file') }
        let(:content) { "Test content\nwith multiple lines" }

        before do
          temp_file.write(content)
          temp_file.close
        end

        after do
          temp_file.unlink
        end

        it 'reads the file content' do
          expect(reader.read(temp_file.path)).to eq(content)
        end
      end

      context 'when file does not exist' do
        it 'raises an error' do
          expect { reader.read('/non/existent/file.txt') }.to raise_error(Errno::ENOENT)
        end
      end
    end
  end
end
