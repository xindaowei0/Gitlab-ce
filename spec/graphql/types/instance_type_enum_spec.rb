# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::InstanceTypeEnum do
  specify { expect(described_class.graphql_name).to eq('InstanceTypeEnum') }

  it 'exposes all possible instance types' do
    expect(described_class.values.keys).to contain_exactly('SAAS', 'SELF_MANAGED')
  end
end
