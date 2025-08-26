# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AntiAbuse::AbuseReport::CreateService, feature_category: :insider_threat do
  let_it_be(:user) { create(:user) }
  let_it_be(:reporter) { create(:user) }

  let(:params) do
    {
      user: user,
      reporter: reporter,
      category: 'spam',
      message: 'This user is a spammer.'
    }
  end

  subject(:service_response) { described_class.new(params).execute }

  describe '#execute' do
    context 'when creation is successful' do
      it 'creates an AbuseReport correctly' do
        expect { service_response }.to change { AbuseReport.count }.by(1)

        abuse_report = AbuseReport.last

        expect(abuse_report.user).to eq(user)
        expect(abuse_report.reporter).to eq(reporter)
        expect(abuse_report.category).to eq('spam')
        expect(abuse_report.message).to eq('This user is a spammer.')
      end

      it 'returns a successful response with payload' do
        expect(service_response).to be_success
        expect(service_response.payload).to be_a(AbuseReport)
      end

      it 'calls #notify on the abuse report' do
        allow_next_instance_of(AbuseReport) do |report|
          expect(report).to receive(:notify)
        end

        service_response
      end

      it 'does not trigger snoplow event' do
        service_response

        expect_no_snowplow_event
      end

      context 'when track_snowplow_event is true' do
        subject(:service_response) { described_class.new(params).execute(track_snowplow_event: true) }

        it 'creates an AbuseReport' do
          expect { service_response }.to change { AbuseReport.count }.by(1)
        end

        it 'tracks the submit_form event' do
          service_response

          expect_snowplow_event(
            category: 'ReportAbuse',
            action: 'submit_form',
            property: 'spam',
            user: user
          )
        end
      end
    end

    context 'when creation fails' do
      before do
        params.delete(:user) # user is required
      end

      it 'does not create an AbuseReport' do
        expect { service_response }.not_to change { AbuseReport.count }
      end

      it 'returns an error response' do
        expect(service_response).to be_error
        expect(service_response.message).to eq('AbuseReport record was not created')
      end

      it 'does not trigger snoplow event' do
        service_response

        expect_no_snowplow_event
      end
    end
  end
end
