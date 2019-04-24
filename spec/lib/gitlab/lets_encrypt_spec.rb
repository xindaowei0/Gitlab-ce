# frozen_string_literal: true

require 'spec_helper'

describe ::Gitlab::LetsEncrypt do
  include LetsEncryptHelpers

  before do
    allow_any_instance_of(ApplicationSetting).to receive(:lets_encrypt_notification_email) do
      'myemail@test.example.com'
    end
    allow_any_instance_of(ApplicationSetting).to receive(:lets_encrypt_terms_of_service_accepted) do
      true
    end
  end

  describe '.client' do
    subject { described_class.client }

    before do
      stub_lets_encrypt_client_init
    end

    it 'returns valid acme client' do
      expect(subject).to be_kind_of(Acme::Client)
    end

    context 'when disabled' do
      before do
        allow(described_class).to receive(:enabled?).and_return(false)
      end

      it 'raises error' do
        expect do
          subject
        end.to raise_error('Acme integration is disabled')
      end
    end
  end

  describe '.enabled?' do
    subject { described_class.enabled? }

    context 'when terms of service are accepted' do
      it { is_expected.to eq(true) }

      context 'when feature flag is disabled' do
        before do
          stub_feature_flags(pages_auto_ssl: false)
        end

        it { is_expected.to eq(false) }
      end
    end

    context 'when terms of service are not accepted' do
      before do
        allow_any_instance_of(ApplicationSetting).to receive(:lets_encrypt_terms_of_service_accepted) do
          false
        end
      end

      it { is_expected.to eq(false) }
    end
  end

  describe '.terms_of_service_url' do
    subject { described_class.terms_of_service_url }

    before do
      stub_lets_encrypt_client_init
    end

    it 'returns valid url' do
      expect(subject).to eq("https://letsencrypt.org/documents/LE-SA-v1.2-November-15-2017.pdf")
    end
  end
end
