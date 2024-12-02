# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Kas::AgentWarningsType, feature_category: :k8s_agent do
  include GraphqlHelpers

  let(:fields) { %i[version] }

  it { expect(described_class.graphql_name).to eq('AgentWarnings') }
  it { expect(described_class.description).to eq('List of warnings for a connected Agent') }
  it { expect(described_class).to have_graphql_fields(fields) }
end
