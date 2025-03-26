# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Import::SourceSystemUsers, feature_category: :importers do
  let(:url) { 'https://gitlab.example.com' }
  let(:token) { 'token' }
  let(:configuration) { build(:bulk_import_configuration, url: url, access_token: token) }
  let(:service) { described_class.new(configuration) }
  let(:fetch_service) { instance_double(Gitlab::Import::SourceUserFetchService) }

  before do
    allow(Gitlab::Import::SourceUserFetchService).to receive(:new)
      .with(configuration)
      .and_return(fetch_service)
  end

  describe '#ghost_user_id' do
    context 'when ghost user is found' do
      let(:ghost_user) { { 'id' => 'gid://gitlab/User/210', 'username' => 'ghost', 'type' => 'GHOST' } }

      it 'returns the numeric ID from the GlobalID' do
        expect(fetch_service).to receive(:find_user_by_type).with('GHOST').and_return(ghost_user)

        expect(service.ghost_user_id).to eq('210')
      end
    end

    context 'when ghost user is not found' do
      it 'returns nil' do
        expect(fetch_service).to receive(:find_user_by_type).with('GHOST').and_return(nil)

        expect(service.ghost_user_id).to be_nil
      end
    end

    context 'when ghost user has no ID' do
      let(:ghost_user) { { 'username' => 'ghost', 'type' => 'GHOST' } }

      it 'returns nil' do
        expect(fetch_service).to receive(:find_user_by_type).with('GHOST').and_return(ghost_user)

        expect(service.ghost_user_id).to be_nil
      end
    end

    context 'when ghost user has an empty ID' do
      let(:ghost_user) { { 'id' => '', 'username' => 'ghost', 'type' => 'GHOST' } }

      it 'returns nil' do
        expect(fetch_service).to receive(:find_user_by_type).with('GHOST').and_return(ghost_user)

        expect(service.ghost_user_id).to be_nil
      end
    end

    context 'when GlobalID cannot be parsed' do
      let(:ghost_user) { { 'id' => 'invalid-gid', 'username' => 'ghost', 'type' => 'GHOST' } }

      it 'returns nil' do
        expect(fetch_service).to receive(:find_user_by_type).with('GHOST').and_return(ghost_user)
        expect(GlobalID).to receive(:parse).with('invalid-gid').and_return(nil)

        expect(service.ghost_user_id).to be_nil
      end
    end

    context 'when an error occurs' do
      let(:error) { StandardError.new('API error') }

      it 'logs the error and returns nil' do
        expect(fetch_service).to receive(:find_user_by_type).with('GHOST').and_raise(error)
        expect(::Import::Framework::Logger).to receive(:error).with(
          message: "Failed to fetch source GHOST user error: #{error}"
        )

        expect(service.ghost_user_id).to be_nil
      end
    end
  end
end
