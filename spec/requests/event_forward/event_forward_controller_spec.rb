# frozen_string_literal: true

require 'spec_helper'

RSpec.describe EventForward::EventForwardController, feature_category: :product_analytics do
  let(:emitter) { instance_double(SnowplowTracker::Emitter) }
  let(:tracker) { instance_double(Gitlab::Tracking::Destinations::Snowplow, emitter: emitter) }
  let(:logger) { instance_double(Logger) }
  let(:payload) do
    {
      'data' => [
        { "event_name" => 'test_event' },
        { "event_name" => 'another_event' }
      ]
    }
  end

  before do
    allow(Gitlab::Tracking).to receive(:tracker).and_return(tracker)
    allow(EventForward::Logger).to receive(:build).and_return(logger)
    allow(logger).to receive(:info)
    allow(emitter).to receive(:input)
  end

  describe 'POST #forward' do
    let(:request) { post event_forwarding_path, params: payload, as: :json }

    context 'when product usage data is enabled' do
      it 'forwards each event to the emitter' do
        payload['data'].each do |event|
          expect(emitter).to receive(:input).with(event)
        end

        request
      end

      it 'logs the number of enqueued events' do
        expect(logger).to receive(:info).with("Enqueued events for forwarding. Count: #{payload['data'].size}")

        request
      end

      it 'returns successful response' do
        request

        expect(response).to have_gitlab_http_status(:ok)
        expect(response.body).to be_empty
      end
    end
  end
end
