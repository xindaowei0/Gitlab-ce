# frozen_string_literal: true

require 'spec_helper'

RSpec.describe API::Entities::Clusters::ReceptiveAgent, feature_category: :deployment_management do
  let_it_be(:agent) { create(:cluster_agent, :receptive) }
  let_it_be(:project) { agent.project }

  subject { described_class.new(config).as_json }

  context 'with public key auth' do
    let(:config) { create(:cluster_agent_url_configuration, :public_key_auth, agent: agent) }

    it do
      is_expected.to include(
        id: config.agent_id,
        token: Base64.encode64(config.private_key)
      )
    end
  end

  context 'with certificate auth' do
    let(:config) { create(:cluster_agent_url_configuration, :certificate_auth, agent: agent) }

    it do
      is_expected.to include(
        id: config.agent_id,
        client_cert: config.client_cert,
        client_key: config.client_key,
        ca_cert: config.ca_cert,
        tls_host: config.tls_host
      )
    end
  end
end
