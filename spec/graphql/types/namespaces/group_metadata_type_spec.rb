# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Namespaces::GroupMetadataType, feature_category: :groups_and_projects do
  let(:type) { described_class }

  it 'has the correct name' do
    expect(type.graphql_name).to eq('GroupMetadata')
  end

  specify { expect(type).to require_graphql_authorizations(:read_group_metadata) }

  it 'implements the Types::Namespaces::GroupInterface' do
    expect(type.interfaces).to include(Types::Namespaces::GroupInterface)
  end
end
