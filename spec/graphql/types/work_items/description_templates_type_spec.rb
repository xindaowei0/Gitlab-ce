# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::WorkItems::DescriptionTemplatesType, feature_category: :portfolio_management do
  include GraphqlHelpers

  it 'exposes the expected fields' do
    expected_fields = %i[id content name]

    expected_fields.each do |field|
      expect(described_class).to have_graphql_field(field)
    end
  end
end
