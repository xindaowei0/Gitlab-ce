# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveContext::Clients::Elasticsearch, :elasticsearch do
  let(:elasticsearch_client) { described_class.new }
  let(:mock_client) { instance_double(Elasticsearch::Client) }

  before do
    allow(Elasticsearch::Client).to receive(:new).and_return(mock_client)
  end

  describe '#initialize' do
    it 'creates a new Elasticsearch::Client' do
      expect(Elasticsearch::Client).to receive(:new)
      elasticsearch_client
    end
  end

  describe 'delegated methods' do
    %i[ping info search count cat reindex delete_by_query indices delete cluster tasks bulk].each do |method|
      it "delegates #{method} to the Elasticsearch::Client" do
        expect(mock_client).to receive(method)
        elasticsearch_client.public_send(method)
      end
    end
  end
end
