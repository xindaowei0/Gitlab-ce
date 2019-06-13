# frozen_string_literal: true

require 'spec_helper'

describe ::Gitlab::LetsEncrypt do
  include LetsEncryptHelpers

  before do
    stub_lets_encrypt_settings
  end

  describe '.enabled?' do
    let(:project) { create(:project) }
    let(:pages_domain) { create(:pages_domain, project: project) }

    subject { described_class.enabled?(pages_domain) }

    it 'delegates to ::Gitlab::LetsEncrypt::Client' do
      expect_any_instance_of(::Gitlab::LetsEncrypt::Client).to receive(:enabled?).and_call_original

      is_expected.to eq(true)
    end

    context 'when feature flag is disabled' do
      before do
        stub_feature_flags(pages_auto_ssl_for_project: false)
      end

      it 'returns false' do
        is_expected.to eq(false)
      end
    end
  end
end
