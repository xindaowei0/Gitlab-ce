# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Cells::DeletedClaim, feature_category: :cell do
  describe 'scopes' do
    let_it_be(:email_claim) do
      described_class.create!(
        deleted_row_identifier: 123,
        source_table: 'emails',
        deleted_row_data: { 'id' => 123, 'email' => 'test@example.com', 'user_id' => 1 }
      )
    end

    let_it_be(:gpg_claim) do
      described_class.create!(
        deleted_row_identifier: 456,
        source_table: 'gpg_key_subkeys',
        deleted_row_data: { 'id' => 456, 'fingerprint' => '1234', 'keyid' => '5678' }
      )
    end

    let_it_be(:old_claim) do
      described_class.create!(
        deleted_row_identifier: 789,
        source_table: 'emails',
        deleted_row_data: { 'id' => 789 },
        created_at: 2.hours.ago
      )
    end

    describe '.for_table' do
      it 'filters by source table' do
        expect(described_class.for_table('emails')).to contain_exactly(email_claim, old_claim)
        expect(described_class.for_table('gpg_key_subkeys')).to contain_exactly(gpg_claim)
      end
    end

    describe '.recent' do
      it 'orders by created_at descending' do
        expect(described_class.recent).to eq([gpg_claim, email_claim, old_claim])
      end
    end

    describe '.old' do
      it 'returns claims older than 1 hour' do
        expect(described_class.old).to contain_exactly(old_claim)
      end
    end
  end

  describe '#unique_attributes' do
    context 'for emails table' do
      let(:deleted_claim) do
        described_class.new(
          source_table: 'emails',
          deleted_row_identifier: 123,
          deleted_row_data: {
            'id' => 123,
            'email' => 'user@example.com',
            'user_id' => 456,
            'confirmed_at' => '2024-01-01'
          }
        )
      end

      it 'extracts email attribute' do
        expect(deleted_claim.unique_attributes).to eq(
          email: 'user@example.com'
        )
      end
    end

    context 'for gpg_key_subkeys table' do
      let(:deleted_claim) do
        described_class.new(
          source_table: 'gpg_key_subkeys',
          deleted_row_identifier: 789,
          deleted_row_data: {
            'id' => 789,
            'gpg_key_id' => 111,
            'fingerprint' => '1234abcd',
            'keyid' => '5678ef01'
          }
        )
      end

      it 'extracts fingerprint and keyid attributes' do
        expect(deleted_claim.unique_attributes).to eq(
          fingerprint: '1234abcd',
          keyid: '5678ef01'
        )
      end
    end

    context 'for invalid table' do
      let(:deleted_claim) do
        described_class.new(
          source_table: 'invalid_table',
          deleted_row_identifier: 999,
          deleted_row_data: { 'id' => 999, 'data' => 'value' }
        )
      end

      it 'returns empty hash' do
        expect(deleted_claim.unique_attributes).to eq({})
      end
    end
  end

  describe '#claim_key' do
    let(:deleted_claim) do
      described_class.new(
        source_table: 'emails',
        deleted_row_identifier: 123,
        deleted_row_data: {}
      )
    end

    it 'returns array with source_table and deleted_row_identifier' do
      expect(deleted_claim.claim_key).to eq(['emails', 123])
    end
  end

  describe 'integration with trigger' do
    it 'can be created from trigger data' do
      claim = described_class.create!(
        deleted_row_identifier: 100,
        source_table: 'emails',
        deleted_row_data: {
          'id' => 100,
          'email' => 'deleted@example.com',
          'user_id' => 50,
          'created_at' => '2024-01-01T00:00:00',
          'updated_at' => '2024-01-01T00:00:00'
        }
      )

      expect(claim).to be_persisted
      expect(claim.deleted_row_data['email']).to eq('deleted@example.com')
    end
  end
end
