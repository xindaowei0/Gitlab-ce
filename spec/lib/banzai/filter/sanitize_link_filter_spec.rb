# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Banzai::Filter::SanitizeLinkFilter, feature_category: :team_planning do
  include FilterSpecHelper

  describe 'custom allowlist' do
    it_behaves_like 'XSS prevention'
    it_behaves_like 'sanitize link'
  end

  it_behaves_like 'a filter timeout' do
    let(:text) { 'text' }
    let(:expected_result) { described_class::COMPLEX_MARKDOWN_MESSAGE }
    let(:expected_timeout) { described_class::SANITIZATION_RENDER_TIMEOUT }
  end
end
