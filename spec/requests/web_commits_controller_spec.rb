# frozen_string_literal: true

require 'spec_helper'

RSpec.describe WebCommitsController, type: :request, feature_category: :source_code_management do
  describe 'GET #public_key' do
    context 'when Gitaly is available' do
      let(:public_key) { 'sample_public_key_content' }

      before do
        allow_next_instance_of(::Gitlab::GitalyClient::ServerService) do |instance|
          allow(instance).to receive_message_chain(:server_signature, :public_key).and_return(public_key)
        end
      end

      it 'returns the public key' do
        get '/-/web-commits.ssh'

        expect(response).to have_gitlab_http_status(:ok)
        expect(response.body).to eq(public_key)
      end

      it 'caches the public key' do
        expect(Rails.cache).to receive(:fetch)
                           .with(WebCommitsController::GITALY_PUBLIC_KEY_CACHE_KEY, expires_in: 1.hour.to_i)
                           .and_call_original

        get '/-/web-commits.ssh'
      end
    end

    context 'when Gitaly is unavailable' do
      before do
        allow_next_instance_of(::Gitlab::GitalyClient::ServerService) do |instance|
          allow(instance).to receive(:server_signature).and_raise(GRPC::Unavailable)
        end
      end

      it 'returns a service unavailable error' do
        get '/-/web-commits.ssh'

        expect(response).to have_gitlab_http_status(:service_unavailable)
        expect(response.body).to eq(WebCommitsController::GITALY_UNAVAILABLE_MSG)
      end

      it 'tracks the exception' do
        expect(Gitlab::ErrorTracking).to receive(:track_exception)
                                     .with(an_instance_of(GRPC::Unavailable), hash_including(:controller, :method))

        get '/-/web-commits.ssh'
      end
    end
  end
end
