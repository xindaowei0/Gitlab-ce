# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::BackgroundMigration::BackfillSecurityPolicies, feature_category: :security_policy_management do
  it 'correctly migrates policies' do
    # no-op
  end
end
