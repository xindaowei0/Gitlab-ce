# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Bitbucket::Client, feature_category: :importers do
  let(:workspace) { 'my-workspace' }
  let(:options) { { token: 'someToken' } }

  subject(:client) { described_class.new(options) }

  describe '#users' do
    let(:path) { "/workspaces/#{workspace}/members" }

    it 'requests a collection' do
      expect(Bitbucket::Paginator).to receive(:new).with(anything, path, :user, page_number: nil, limit: nil)

      client.users(workspace)
    end

    it 'requests a collection with offset and limit' do
      page = 10
      limit = 100

      expect(Bitbucket::Paginator).to receive(:new).with(anything, path, :user, page_number: page, limit: limit)

      client.users(workspace, page_number: page, limit: limit)
    end
  end
end
