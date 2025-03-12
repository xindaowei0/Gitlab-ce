# frozen_string_literal: true

require 'fast_spec_helper'
require 'tempfile'
require_relative '../../scripts/custom_exit_code_parser'

RSpec.describe CustomExitCodeParser, feature_category: :tooling do
  let(:null_logger) { Logger.new(File::NULL) }
  let(:mock_file_reader) { instance_double('CustomExitCodeParser::DefaultFileReader') }
  let(:mock_slack_notifier) { instance_double('CustomExitCodeParser::SlackNotifier') }

  subject(:parser) do
    described_class.new(
      logger: null_logger,
      file_reader: mock_file_reader,
      slack_notifier: mock_slack_notifier,
      enable_slack_notifications: true
    )
  end

  describe '#find_custom_exit_code' do
    context 'when exit code is 0' do
      it 'returns 0 immediately without checking the trace file' do
        expect(mock_file_reader).not_to receive(:read)
        expect(parser.find_custom_exit_code(0, 'any_file.log')).to eq(0)
      end
    end

    context 'when trace file cannot be read' do
      before do
        allow(mock_file_reader).to receive(:read).and_raise(Errno::ENOENT, 'File not found')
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


    context 'when trace content contains error patterns' do
      before do
        allow(mock_slack_notifier).to receive(:notify)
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
          allow(mock_file_reader).to receive(:read).with('test_file.log').and_return(data[:content])
          expect(parser.find_custom_exit_code(1, 'test_file.log')).to eq(data[:expected_code])
          expect(mock_slack_notifier).to have_received(:notify).with(
            data[:expected_code],
            CustomExitCodeParser::ALERT_REASONS[data[:expected_code]]
          )
        end
      end

      it 'does not send Slack notification when notifications are disabled' do
        parser_without_notifications = described_class.new(
          logger: null_logger,
          file_reader: mock_file_reader,
          slack_notifier: mock_slack_notifier,
          enable_slack_notifications: false
        )

        allow(mock_file_reader).to receive(:read).with('test_file.log').and_return('Error: no space left on device')
        expect(mock_slack_notifier).not_to receive(:notify)
        parser_without_notifications.find_custom_exit_code(1, 'test_file.log')
      end
    end

    context 'when trace content does not match any pattern' do
      it 'returns the original exit code' do
        allow(mock_file_reader).to receive(:read).with('test_file.log').and_return('Some random content')
        expect(parser.find_custom_exit_code(42, 'test_file.log')).to eq(42)
      end
    end
  end

  describe CustomExitCodeParser::DefaultFileReader do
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

  describe CustomExitCodeParser::SlackNotifier do
    let(:logger) { instance_double('Logger', info: nil, error: nil) }
    subject(:notifier) { described_class.new(logger) }

    describe '#notify' do
      let(:exit_code) { 111 }
      let(:alert_reason) { 'Low disk space' }

      before do
        # Mock ENV variables
        allow(ENV).to receive(:[]).with('CI_JOB_URL').and_return('https://gitlab.com/job/123')
        allow(ENV).to receive(:[]).with('CI_PROJECT_URL').and_return('https://gitlab.com/project')
        allow(ENV).to receive(:[]).with('CI_PROJECT_PATH').and_return('group/project')
        allow(ENV).to receive(:[]).with('CI_PIPELINE_URL').and_return('https://gitlab.com/pipeline/456')
        allow(ENV).to receive(:[]).with('CI_PIPELINE_ID').and_return('456')
        allow(ENV).to receive(:[]).with('CI_COMMIT_REF_NAME').and_return('main')
        allow(ENV).to receive(:[]).with('CI_JOB_NAME').and_return('test-job')
      end

      context 'when CI_SLACK_WEBHOOK_URL is not set' do
        before do
          allow(ENV).to receive(:[]).with('CI_SLACK_WEBHOOK_URL').and_return(nil)
        end

        it 'logs the notification but does not send it' do
          expect(Net::HTTP).not_to receive(:new)
          notifier.notify(exit_code, alert_reason)
          expect(logger).to have_received(:info).with(/Reporting.*to Slack channel/)
        end
      end

      context 'when CI_SLACK_WEBHOOK_URL is set' do
        let(:mock_http) { instance_double('Net::HTTP') }
        let(:mock_request) { instance_double('Net::HTTP::Post') }
        let(:mock_response) { instance_double('Net::HTTPResponse') }

        before do
          allow(ENV).to receive(:[]).with('CI_SLACK_WEBHOOK_URL').and_return('https://hooks.slack.com/services/xxx/yyy/zzz')
          allow(URI).to receive(:parse).and_return(instance_double('URI::HTTPS', host: 'hooks.slack.com', port: 443, scheme: 'https', request_uri: '/services/xxx/yyy/zzz'))
          allow(Net::HTTP).to receive(:new).and_return(mock_http)
          allow(Net::HTTP::Post).to receive(:new).and_return(mock_request)
          allow(mock_request).to receive(:content_type=)
          allow(mock_request).to receive(:body=)
          allow(mock_http).to receive(:use_ssl=)
          allow(mock_http).to receive(:request).and_return(mock_response)
        end

        it 'sends a notification to Slack' do
          expect(mock_http).to receive(:request).with(mock_request)
          notifier.notify(exit_code, alert_reason)
        end

        it 'handles exceptions during HTTP request' do
          allow(mock_http).to receive(:request).and_raise(StandardError.new('Connection failed'))
          expect(logger).to receive(:error).with(/Failed to send Slack alert/)
          notifier.notify(exit_code, alert_reason)
        end
      end
    end
  end
end
