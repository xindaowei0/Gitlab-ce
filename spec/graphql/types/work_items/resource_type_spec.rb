# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::WorkItems::ResourceType, feature_category: :team_planning do
  it { expect(described_class.graphql_name).to eq('WorkItemResource') }

  it { expect(described_class).to have_graphql_fields(:url) }
end
