# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Projects::ProjectMetadataType, feature_category: :groups_and_projects do
  let(:type) { described_class }

  it 'has the correct name' do
    expect(type.graphql_name).to eq('ProjectMetadata')
  end

  specify { expect(type).to require_graphql_authorizations(:read_project_metadata) }

  it 'implements the Types::Projects::ProjectInterface' do
    expect(type.interfaces).to include(Types::Projects::ProjectInterface)
  end
end
