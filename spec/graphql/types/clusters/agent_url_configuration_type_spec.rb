# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['ClusterAgentUrlConfiguration'], feature_category: :deployment_management do
  let(:fields) { %i[cluster_agent id url ca_cert tls_host public_key client_cert] }

  it { expect(described_class.graphql_name).to eq('ClusterAgentUrlConfiguration') }

  it { expect(described_class).to require_graphql_authorizations(:read_cluster_agent) }

  it { expect(described_class).to have_graphql_fields(fields) }
end
