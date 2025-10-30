# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::Authz::PersonalAccessTokens::BoundaryTypeEnum, feature_category: :permissions do
  specify { expect(described_class.graphql_name).to eq('PersonalAccessTokenPermissionBoundary') }

  it 'exposes all the boundary values' do
    expect(described_class.values.keys).to include(%w[GROUP PROJECT USER INSTANCE])
  end
end
