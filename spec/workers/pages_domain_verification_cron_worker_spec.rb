require 'spec_helper'

describe PagesDomainVerificationCronWorker do
  subject(:worker) { described_class.new }

  describe '#perform' do
    let!(:verified) { create(:pages_domain) }
    let!(:reverify) { create(:pages_domain, :reverify) }
    let!(:disabled) { create(:pages_domain, :disabled) }

    it 'enqueues a PagesDomainVerificationWorker for domains needing verification' do
      [reverify, disabled].each do |domain|
        expect(PagesDomainVerificationWorker).to receive(:perform_async).with(domain.id)
      end

      expect(PagesDomainVerificationWorker).not_to receive(:perform_async).with(verified.id)

      worker.perform
    end

    context 'when there is domain which should be removed' do
      let!(:domain_for_removal) { create(:pages_domain, :should_be_removed) }

      context 'when domain removal is disabled' do
        before do
          stub_feature_flags(remove_disabled_domains: false)
        end

        it 'does not remove pages domain' do
          expect { worker.perform }.not_to change { PagesDomain.count }
          expect(PagesDomain.find_by(domain: domain_for_removal.domain)).to be_present
        end
      end

      context 'when domain removal is enabled' do
        before do
          stub_feature_flags(remove_disabled_domains: true)
        end

        it 'removes domain' do
          expect { worker.perform }.to change { PagesDomain.count }.by(-1)
          expect(PagesDomain.find_by(domain: domain_for_removal.domain)).to be_nil
        end
      end
    end

    context 'where there is domain which scheduled for removal in the future' do
      let!(:domain_for_removal) { create(:pages_domain, :scheduled_for_removal) }

      context 'when domain removal is enabled' do
        before do
          stub_feature_flags(remove_disabled_domains: true)
        end

        it 'does not remove pages domain' do
          expect { worker.perform }.not_to change { PagesDomain.count }
          expect(PagesDomain.find_by(domain: domain_for_removal.domain)).to be_present
        end
      end
    end
  end
end
