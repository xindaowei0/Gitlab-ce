# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Import::SourceUserFetchService, feature_category: :importers do
  let(:url) { 'https://gitlab.example.com' }
  let(:token) { 'token' }
  let(:configuration) { build(:bulk_import_configuration, url: url, access_token: token) }
  let(:client) { instance_double(BulkImports::Clients::Graphql) }
  let(:service) { described_class.new(configuration) }

  before do
    allow(BulkImports::Clients::Graphql).to receive(:new).with(url: url, token: token).and_return(client)
  end

  describe '#search_users' do
    let(:search_term) { 'GHOST' }
    let(:query) do
      <<~GRAPHQL
        {
          users(search: "#{search_term}") {
            nodes {
              id
              username
              type
            }
          }
        }
      GRAPHQL
    end

    context 'when users are found' do
      let(:users) do
        [
          { 'id' => 'gid://gitlab/User/222', 'username' => 'ghost_placeholder_n1z87g', 'type' => 'PLACEHOLDER' },
          { 'id' => 'gid://gitlab/User/210', 'username' => 'ghost', 'type' => 'GHOST' }
        ]
      end

      let(:response) { { 'data' => { 'users' => { 'nodes' => users } } } }

      it 'returns the users from the GraphQL response' do
        expect(client).to receive(:execute).with(query: query).and_return(response)

        result = service.search_users(search_term)

        expect(result).to eq(users)
      end
    end

    context 'when no users are found' do
      let(:response) { { 'data' => { 'users' => { 'nodes' => [] } } } }

      it 'returns an empty array' do
        expect(client).to receive(:execute).with(query: query).and_return(response)

        result = service.search_users(search_term)

        expect(result).to eq([])
      end
    end

    context 'when nodes is nil' do
      let(:response) { { 'data' => { 'users' => { 'nodes' => nil } } } }

      it 'returns an empty array' do
        expect(client).to receive(:execute).with(query: query).and_return(response)

        result = service.search_users(search_term)

        expect(result).to eq([])
      end
    end

    context 'when the response structure is unexpected' do
      let(:response) { { 'data' => {} } }

      it 'returns an empty array' do
        expect(client).to receive(:execute).with(query: query).and_return(response)

        result = service.search_users(search_term)

        expect(result).to eq([])
      end
    end
  end

  describe '#find_user_by_type' do
    let(:type) { 'GHOST' }
    let(:users) do
      [
        { 'id' => 'gid://gitlab/User/222', 'username' => 'ghost_placeholder_n1z87g', 'type' => 'PLACEHOLDER' },
        { 'id' => 'gid://gitlab/User/210', 'username' => 'ghost', 'type' => 'GHOST' }
      ]
    end

    context 'when a user with the specified type exists' do
      it 'returns the matching user' do
        expect(service).to receive(:search_users).with(type).and_return(users)

        result = service.find_user_by_type(type)

        expect(result).to eq(users[1])
      end
    end

    context 'when no user with the specified type exists' do
      let(:type) { 'ADMIN_BOT' }

      it 'returns nil' do
        expect(service).to receive(:search_users).with(type).and_return(users)

        result = service.find_user_by_type(type)

        expect(result).to be_nil
      end
    end

    context 'when search_users returns an empty array' do
      it 'returns nil' do
        expect(service).to receive(:search_users).with(type).and_return([])

        result = service.find_user_by_type(type)

        expect(result).to be_nil
      end
    end
  end
end
