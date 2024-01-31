# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Ci::Catalog::VerifiedNamespace, feature_category: :pipeline_composition do
  it do
    is_expected.to define_enum_for(:verification_level)
      .with_values({ gitlab_maintained: 100, unverified: 0 })
  end

  describe 'validations' do
    let(:verified_namespace) { subject }

    it { is_expected.to validate_presence_of(:namespace_id) }
    it { is_expected.to validate_presence_of(:verification_level) }
    it { is_expected.to belong_to(:namespace) }

    it do
      verified_namespace.namespace_id = create(:namespace).id
      verified_namespace.verification_level = 0
      is_expected.to validate_uniqueness_of(:namespace_id)
    end
  end
end
