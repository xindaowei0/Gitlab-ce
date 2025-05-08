# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'OneTrust content security policy', feature_category: :application_instrumentation do
  let(:user) { create(:user) }
  let(:onetrust_enabled) { true }

  before do
    stub_config(extra: { one_trust_id: SecureRandom.uuid })
    stub_feature_flags(ecomm_instrumentation: onetrust_enabled)

    visit root_path
  end

  it 'has proper Content Security Policy headers' do
    expect(response_headers['Content-Security-Policy']).to include('https://cdn.cookielaw.org https://*.onetrust.com')
  end

  context 'when disabled' do
    let(:onetrust_enabled) { false }

    it 'does not have Content Security Policy headers' do
      expect(response_headers['Content-Security-Policy']).not_to include('https://cdn.cookielaw.org https://*.onetrust.com')
    end
  end
end
