# frozen_string_literal: true

RSpec.describe ActiveContext::Databases::Elasticsearch::Client do
  let(:options) { { url: 'http://localhost:9200' } }

  subject(:client) { described_class.new(options) }

  describe '#search' do
    let(:elasticsearch_client) { instance_double(Elasticsearch::Client) }
    let(:search_response) { { 'hits' => { 'total' => 5, 'hits' => [] } } }

    before do
      allow(client).to receive(:client).and_return(elasticsearch_client)
      allow(elasticsearch_client).to receive(:search).and_return(search_response)
    end

    it 'calls search on the Elasticsearch client' do
      expect(elasticsearch_client).to receive(:search)
      client.search('query')
    end

    it 'returns a QueryResult object' do
      result = client.search('query')
      expect(result).to be_a(ActiveContext::Databases::Elasticsearch::QueryResult)
    end
  end

  describe '#client' do
    it 'returns an instance of Elasticsearch::Client' do
      expect(Elasticsearch::Client).to receive(:new).with(client.send(:elasticsearch_config))
      client.client
    end
  end

  describe '#prefix' do
    it 'returns default prefix when not specified' do
      expect(client.prefix).to eq('gitlab')
    end

    it 'returns configured prefix' do
      client = described_class.new(options.merge(prefix: 'custom'))
      expect(client.prefix).to eq('custom')
    end
  end
end
