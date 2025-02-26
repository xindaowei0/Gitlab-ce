# frozen_string_literal: true

require 'spec_helper'

RSpec.describe GitlabSchema.types['CiInput'], feature_category: :pipeline_composition do
  specify { expect(described_class.graphql_name).to eq('CiInput') }

  it 'has the correct arguments' do
    expect(described_class.arguments.keys).to match_array(%w[key value])
  end
end
