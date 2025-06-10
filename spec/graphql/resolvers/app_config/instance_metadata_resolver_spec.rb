# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Resolvers::AppConfig::InstanceMetadataResolver, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  include GraphqlHelpers

  describe '#resolve' do
    it 'returns version and revision' do
      expect(resolve(described_class)).to have_attributes(
        version: Gitlab::VERSION,
        revision: Gitlab.revision,
        kas: kind_of(AppConfig::KasMetadata))
    end
  end
end
