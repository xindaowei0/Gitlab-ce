# frozen_string_literal: true

require 'spec_helper'

describe PagesDomainAcmeOrder do
  describe '.expired' do
    let!(:not_expired_order) { create :pages_domain_acme_order }
    let!(:expired_order) { create :pages_domain_acme_order, :expired }

    it 'returns only expired orders' do
      expect(described_class.count).to eq(2)
      expect(described_class.expired).to eq([expired_order])
    end
  end

  subject { create(:pages_domain_acme_order) }

  describe 'associations' do
    it { is_expected.to belong_to(:pages_domain) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:pages_domain) }
    it { is_expected.to validate_presence_of(:expires_at) }
    it { is_expected.to validate_presence_of(:url) }
    it { is_expected.to validate_presence_of(:challenge_token) }
    it { is_expected.to validate_presence_of(:challenge_file_content) }
    it { is_expected.to validate_presence_of(:private_key) }
  end
end
