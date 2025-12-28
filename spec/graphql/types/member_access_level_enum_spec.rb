# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::MemberAccessLevelEnum, feature_category: :groups_and_projects do
  specify { expect(described_class.graphql_name).to eq('MemberAccessLevel') }

  it 'exposes all the existing access levels' do
    expect(described_class.values.keys).to include(*%w[GUEST PLANNER REPORTER SECURITY_MANAGER DEVELOPER MAINTAINER
      OWNER])
  end

  ## This test should be removed after the rollout of the security manager feature flag.
  it 'exposes all the existing access levels even when security manager disabled', :disable_security_manager do
    expect(described_class.values.keys).to include(*%w[GUEST PLANNER REPORTER SECURITY_MANAGER DEVELOPER MAINTAINER
      OWNER])
  end
end
