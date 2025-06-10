# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Integrations::SlackEvents::UrlVerificationService, feature_category: :not_owned do # rubocop:todo RSpec/FeatureCategory -- feature category removed in https://gitlab.com/gitlab-com/www-gitlab-com/-/merge_requests/139669
  describe '#execute' do
    it 'returns the challenge' do
      expect(described_class.new({ challenge: 'foo' }).execute).to eq({ challenge: 'foo' })
    end
  end
end
