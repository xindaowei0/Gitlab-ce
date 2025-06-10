# frozen_string_literal: true

require 'spec_helper'

RSpec.describe AppConfig::InstanceMetadataPolicy, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  subject { described_class.new(user, AppConfig::InstanceMetadata.new) }

  context 'for any logged-in user' do
    let(:user) { create(:user) }

    specify { expect_allowed(:read_instance_metadata) }
  end

  context 'for anonymous users' do
    let(:user) { nil }

    specify { expect_disallowed(:read_instance_metadata) }
  end
end
