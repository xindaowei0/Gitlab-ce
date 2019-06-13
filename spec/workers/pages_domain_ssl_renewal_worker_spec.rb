# frozen_string_literal: true

require 'spec_helper'

describe PagesDomainSslRenewalWorker do
  include LetsEncryptHelpers

  subject(:worker) { described_class.new }

  let(:domain) { create(:pages_domain) }

  before do
    stub_lets_encrypt_settings
  end

  describe '#perform' do
    it 'delegates to ObtainLetsEncryptCertificateService' do
      service = double(:service)
      expect(::PagesDomains::ObtainLetsEncryptCertificateService).to receive(:new).with(domain).and_return(service)
      expect(service).to receive(:execute)

      worker.perform(domain.id)
    end

    shared_examples 'does nothing' do
      it 'does nothing' do
        expect(::PagesDomains::ObtainLetsEncryptCertificateService).not_to receive(:new)
      end
    end

    context 'when database is read-only' do
      before do
        allow(Gitlab::Database).to receive(:read_only?).and_return(true)
      end

      include_examples 'does nothing'
    end

    context 'when domain was deleted' do
      before do
        domain.destroy!
      end

      include_examples 'does nothing'
    end

    context 'when domain is disabled' do
      let(:domain) { create(:pages_domain, :disabled) }

      include_examples 'does nothing'
    end
  end
end
