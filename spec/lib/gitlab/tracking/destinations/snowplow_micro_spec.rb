# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Tracking::Destinations::SnowplowMicro, feature_category: :application_instrumentation do
  include StubENV

  let(:snowplow_micro_settings) do
    {
      enabled: true,
      address: address
    }
  end

  let(:address) { "gdk.test:9091" }

  before do
    allow(Rails.env).to receive(:development?).and_return(true)
  end

  it { is_expected.to delegate_method(:flush).to(:tracker) }

  describe '#frontend_client_options' do
    let_it_be(:group) { create :group }

    before do
      stub_config(snowplow_micro: snowplow_micro_settings)
    end

    context 'when snowplow is enabled' do
      before do
        stub_application_setting(snowplow_enabled?: true)
        stub_feature_flags(additional_snowplow_tracking: true)
      end

      it 'includes snowplow_options with Snowplow micro-specific overrides' do
        options = subject.frontend_client_options(group)

        expect(options).to include(
          protocol: 'http',
          port: 9091,
          forceSecureTracker: false
        )
      end
    end

    context 'when snowplow is disabled' do
      before do
        stub_application_setting(snowplow_enabled?: false)
        allow(Gitlab).to receive(:host_with_port).and_return('gitlab.example.com')
        allow(Gitlab.config.gitlab).to receive(:https).and_return(true)
      end

      it 'returns product_usage_events options' do
        options = subject.frontend_client_options(group)

        expect(options).to include(
          hostname: 'gitlab.example.com',
          postPath: '/-/collect_events',
          forceSecureTracker: true
        )
      end
    end
  end
end
