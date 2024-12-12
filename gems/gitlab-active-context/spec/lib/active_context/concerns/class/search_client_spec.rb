# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveContext::Concerns::Class::SearchClient, :elasticsearch do
  let(:dummy_class) do
    Class.new do
      include ActiveContext::Concerns::Class::SearchClient
    end
  end

  let(:instance) { dummy_class.new }

  describe '#elasticsearch_config' do
    it 'returns the base config' do
      expect(instance).to receive(:base_config)
      instance.elasticsearch_config
    end
  end

  describe '#opensearch_config' do
    context 'when AWS is not configured' do
      before do
        allow(instance).to receive(:config).and_return({})
      end

      it 'returns the base config' do
        expect(instance).to receive(:base_config)
        instance.opensearch_config
      end
    end

    context 'when AWS is configured' do
      let(:aws_config) { { aws: true, aws_region: 'us-west-2' } }
      let(:base_config) { { some: 'config' } }
      let(:credentials) { double('AWS::Credentials') }

      before do
        allow(instance).to receive(:config).and_return(aws_config)
        allow(instance).to receive(:base_config).and_return(base_config)
        allow(instance).to receive(:resolve_aws_credentials).and_return(credentials)
      end

      it 'returns an array with base config, credentials, and region' do
        expect(instance.opensearch_config).to eq([base_config, credentials, 'us-west-2'])
      end
    end
  end

  describe '#base_config' do
    let(:config) do
      {
        url: ['http://localhost:9200'],
        client_request_timeout: 30,
        retry_on_failure: 3
      }
    end

    before do
      allow(instance).to receive(:config).and_return(config)
    end

    it 'returns a hash with the correct configuration' do
      expect(instance.base_config).to include(
        adapter: :net_http,
        urls: ['http://localhost:9200'],
        transport_options: {
          request: {
            timeout: 30,
            open_timeout: described_class::OPEN_TIMEOUT
          }
        },
        randomize_hosts: true,
        retry_on_failure: 3
      )
    end
  end

  describe '#resolve_aws_credentials' do
    context 'when static credentials are provided' do
      let(:config) do
        {
          aws_access_key: 'access_key',
          aws_secret_access_key: 'secret_key'
        }
      end

      before do
        allow(instance).to receive(:config).and_return(config)
      end

      it 'returns static credentials' do
        credentials = instance.resolve_aws_credentials
        expect(credentials).to be_a(Aws::Credentials)
        expect(credentials.access_key_id).to eq('access_key')
        expect(credentials.secret_access_key).to eq('secret_key')
      end
    end

    context 'when static credentials are not provided' do
      let(:config) { {} }
      let(:mock_provider) { double('CredentialProvider', set?: true) }

      before do
        allow(instance).to receive(:config).and_return(config)
        allow(Aws::CredentialProviderChain).to receive_message_chain(:new, :resolve).and_return(mock_provider)
      end

      it 'returns credentials from the AWS credential provider chain' do
        expect(instance.resolve_aws_credentials).to eq(mock_provider)
      end
    end
  end
end
