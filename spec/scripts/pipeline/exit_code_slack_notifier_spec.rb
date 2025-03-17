# frozen_string_literal: true

require 'fast_spec_helper'
require_relative '../../../scripts/pipeline/exit_code_slack_notifier'

RSpec.describe ExitCodeSlackNotifier, feature_category: :tooling do
  let(:ci_job_url)   { 'https://gitlab.com/job/123' }
  let(:project_url)  { 'https://gitlab.com/project' }
  let(:project_path) { 'group/project' }
  let(:pipeline_url) { 'https://gitlab.com/pipeline/1' }
  let(:logger)       { instance_double(Logger, info: nil, error: nil) }
  let(:channel)      { described_class::DEFAULT_SLACK_CHANNEL }

  subject(:notifier) { described_class.new(logger) }

  before do
    stub_env(
      'CI_JOB_URL' => ci_job_url,
      'CI_PROJECT_URL' => project_url,
      'CI_PROJECT_PATH' => project_path,
      'CI_PIPELINE_URL' => pipeline_url,
      'CI_PIPELINE_ID' => '1',
      'CI_COMMIT_REF_NAME' => 'main',
      'CI_JOB_NAME' => 'test-job'
    )
  end

  describe '#initialize' do
    it 'creates default logger when not provided' do
      notifier = described_class.new
      expect(notifier.logger).to be(StdoutLogger)
    end
  end

  describe '#notify' do
    let(:exit_code) { 111 }
    let(:alert_reason) { 'Low disk space' }

    before do
      stub_env(
        'CI_JOB_URL' => ci_job_url,
        'CI_PROJECT_URL' => project_url,
        'CI_PROJECT_PATH' => 'group/project',
        'CI_PIPELINE_URL' => pipeline_url,
        'CI_PIPELINE_ID' => '1',
        'CI_COMMIT_REF_NAME' => 'main',
        'CI_JOB_NAME' => 'test-job'
      )
    end

    context 'when CI_SLACK_WEBHOOK_URL is not set' do
      before do
        stub_env('CI_SLACK_WEBHOOK_URL', nil)
      end

      it 'logs that notification is skipped and does not send it' do
        expect(Net::HTTP).not_to receive(:new)

        notifier.notify(exit_code: exit_code, alert_reason: alert_reason)

        expect(logger).to have_received(:info).with(
          'CI_SLACK_WEBHOOK_URL is not set. Skipping Slack notification.'
        )
      end
    end

    context 'when CI_SLACK_WEBHOOK_URL is set' do
      let(:http_double) { instance_double(Net::HTTP) }
      let(:request_double) { instance_double(Net::HTTP::Post) }

      before do
        stub_env('CI_SLACK_WEBHOOK_URL', 'https://hooks.slack.com/services/xxx/yyy/zzz')

        allow(http_double).to receive(:use_ssl=)

        allow(Net::HTTP).to receive(:new).and_return(http_double)
        allow(Net::HTTP::Post).to receive(:new).and_return(request_double)

        allow(request_double).to receive(:content_type=)
      end

      context 'when HTTP returns exception' do
        let(:exception_msg) { 'Connection failed' }

        before do
          allow(http_double).to receive(:request).and_raise(StandardError.new(exception_msg))
          allow(request_double).to receive(:body=)
        end

        it 'logs an error message' do
          expect do
            notifier.notify(exit_code: exit_code, alert_reason: alert_reason, slack_channel: channel)
          end.not_to raise_error

          expect(logger).to have_received(:error).with("Failed to send Slack alert: #{exception_msg}")
        end
      end

      context 'when HTTP request succeeds' do
        before do
          allow(http_double).to receive(:request).and_return(true)
        end

        it 'sends a notification to Slack' do
          expect(request_double).to receive(:body=).with(
            JSON.dump({ # rubocop:disable Gitlab/Json -- JSON is sufficient
              blocks: [
                {
                  type: "section",
                  text: {
                    type: "mrkdwn",
                    text: "*<#{project_url}|#{project_path}> pipeline <#{pipeline_url}|#1> needs attention*"
                  }
                },
                {
                  type: "section",
                  fields: [
                    {
                      type: "mrkdwn",
                      text: "*Branch:* \n`main`"
                    },
                    {
                      type: "mrkdwn",
                      text: "*Job:* \n<#{ci_job_url}|test-job>"
                    },
                    {
                      type: "mrkdwn",
                      text: "*Error code:* \n`111`"
                    },
                    {
                      type: "mrkdwn",
                      text: "*Reason:* \nLow disk space"
                    }
                  ]
                }
              ],
              channel: channel
            }))

          notifier.notify(exit_code: exit_code, alert_reason: alert_reason)

          expect(http_double).to have_received(:request)
          expect(logger).to have_received(:info).with("Reported #{ci_job_url} to Slack channel #{channel}")
        end
      end
    end
  end
end
