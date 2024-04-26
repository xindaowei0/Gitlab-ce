# frozen_string_literal: true

require 'fast_spec_helper'
require_relative '../../../scripts/release_environment/notification'

RSpec.describe ReleaseEnvironmentNotification, feature_category: :delivery do
  subject(:notification) { described_class.new }

  describe '#execute' do
    context 'when NOT all environment variables are provided' do
      before do
        # CI_PIPELINE_ID supposes to be set by the CI pipeline, so we don't check it.
        stub_env('ENVIRONMENT', nil)
      end

      it 'do not trigger a notification' do
        expect { notification.execute }.to raise_error(RuntimeError)
        expect(notification).not_to receive(:trigger_notification)
      end
    end

    context 'when an environment variable is set and empty' do
      before do
        stub_env('ENVIRONMENT', '')
      end

      it 'do not trigger a notification' do
        expect { notification.execute }.to raise_error(RuntimeError)
        expect(notification).not_to receive(:trigger_notification)
      end
    end

    context 'when all environment variables are provided' do
      before do
        stub_env('CI_PIPELINE_ID', '1')
        stub_env('ENVIRONMENT', 'my-env')
        stub_env('VERSIONS', '{"gitlab": "12.7.0"}')
        stub_env('OPS_RELEASE_TOOLS_PIPELINE_TOKEN', 'token')
        stub_env('RELEASE_ENVIRONMENT_NOTIFICATION_TYPE', 'qa')

        allow(response).to receive(:body).and_return('{ "msg": "something" }')
      end

      let(:response) { Net::HTTPSuccess.new('', 200, '') }

      it 'triggers a notification' do
        expect(notification).to receive(:trigger_notification)
        .and_return(response)

        notification.execute
      end
    end
  end
end
