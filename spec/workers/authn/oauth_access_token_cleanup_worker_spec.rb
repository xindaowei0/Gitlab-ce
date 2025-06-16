# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Authn::OauthAccessTokenCleanupWorker, feature_category: :system_access do
  describe '#perform' do
    subject(:worker) { described_class.new }

    before do
      create(:oauth_access_token, :revoked, id: 1)
      create(:oauth_access_token, id: 2, created_at: 4.hours.ago)
      create(:oauth_access_token, id: 3, created_at: 3.hours.ago)
      create(:oauth_access_token, :revoked, id: 4, created_at: 3.hours.ago)
    end

    let_it_be(:live_token) { create(:oauth_access_token, id: 5, created_at: 2.minutes.ago) }

    it 'deletes revoked and expired tokens' do
      expect(OauthAccessToken.count).to eq(5)

      worker.perform

      expect(OauthAccessToken.ids).to contain_exactly(live_token.id)
    end

    context 'with FF disabled' do
      before do
        stub_feature_flags(cleanup_access_tokens: false)
      end

      it 'does not clean up tokens' do
        expect { worker.perform }.not_to change { OauthAccessToken.count }
      end
    end

    context 'with batches' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 2)
      end

      it 'performs deletes in multiple batches' do
        sql_queries = ActiveRecord::QueryRecorder.new { worker.perform }.log

        delete_count = sql_queries.count { |query| query.start_with?('DELETE FROM "oauth_access_tokens"') }

        expect(delete_count).to eq(3)
        expect(OauthAccessToken.ids).to contain_exactly(live_token.id)
      end
    end

    context 'when runtime limit is reached' do
      before do
        stub_const("#{described_class}::BATCH_SIZE", 2)

        allow_next_instance_of(Gitlab::Metrics::RuntimeLimiter) do |runtime_limiter|
          allow(runtime_limiter).to receive(:over_time?).and_return(true)
        end
      end

      it 'reschedules the worker' do
        expect(described_class).to receive(:perform_in).with(2.minutes).twice
        worker.perform
      end

      it 'does not process any more records' do
        worker.perform
        expect(OauthAccessToken.count).to eq(3)
      end
    end
  end
end
