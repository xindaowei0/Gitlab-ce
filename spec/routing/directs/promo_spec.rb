# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Promo site URLs', 'about', feature_category: :shared do
  describe 'promo_url' do
    subject { promo_url }

    it { is_expected.to eq('https://about.gitlab.com') }
  end

  describe 'promo_pricing_url' do
    subject { promo_pricing_url }

    it { is_expected.to eq('https://about.gitlab.com/pricing') }
  end
end
