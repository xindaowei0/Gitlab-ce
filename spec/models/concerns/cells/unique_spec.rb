# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Cells::Unique, feature_category: :cell do
  let_it_be(:user) { create(:user) }
  let(:test_klass) { ::User }

  describe 'configuration' do
    it 'sets and retrieves cell configuration' do
      test_klass.cells_config(type: :user, source_type: :rails_table_users)
      test_klass.cells_unique_attribute(:email, type: :string)
      test_klass.cells_unique_attribute(:username, type: :string)

      expect(test_klass.cells_type).to eq(:user)
      expect(test_klass.cells_source_type).to eq(:rails_table_users)
      expect(test_klass.cells_unique_attributes).to eq(email: { type: :string }, username: { type: :string })
    end
  end

  describe '.claim_and_commit' do
    let(:claim_service) { instance_double(Gitlab::TopologyServiceClient::ClaimService) }

    before do
      allow(Gitlab::TopologyServiceClient::ClaimService).to receive(:new).and_return(claim_service)
    end

    it 'yields directly when changes are empty' do
      expect(claim_service).not_to receive(:claim_and_commit)

      yielded = false
      described_class.claim_and_commit({}) { yielded = true }

      expect(yielded).to be true
    end

    it 'calls claim service when changes exist' do
      changes = { ['users', 1] => { 'email' => %w[old new] } }
      expect(claim_service).to receive(:claim_and_commit).with(changes)

      described_class.claim_and_commit(changes)
    end
  end

  describe '.rollback' do
    let(:claim_service) { instance_double(Gitlab::TopologyServiceClient::ClaimService) }

    it 'delegates to claim service' do
      allow(Gitlab::TopologyServiceClient::ClaimService).to receive(:new).and_return(claim_service)
      expect(claim_service).to receive(:rollback)

      described_class.rollback
    end
  end

  describe 'callbacks' do
    let(:instance) { build(:user) }

    context 'when cells are enabled' do
      before do
        allow(Gitlab.config.cell).to receive(:enabled).and_return(true)
      end

      describe 'after_save callback' do
        it 'calls inspect_save_changes after saving' do
          email_inspector = instance_double(Cells::InspectChanges)
          user_inspector = instance_double(Cells::InspectChanges)

          expect(Cells::InspectChanges).to receive(:new).with(an_instance_of(Email)).and_return(email_inspector)
          expect(Cells::InspectChanges).to receive(:new).with(instance).and_return(user_inspector)
          expect(email_inspector).to receive(:inspect_changes)
          expect(user_inspector).to receive(:inspect_changes)

          instance.save!
        end
      end

      describe 'before_destroy callback' do
        it 'calls inspect_destroy_changes before destroying' do
          inspector = instance_double(Cells::InspectChanges)

          expect(Cells::InspectChanges).to receive(:new).with(user, destroy: true).and_return(inspector)
          expect(inspector).to receive(:inspect_changes)
          user.destroy!
        end
      end

      context 'when feature flag is disabled' do
        before do
          stub_feature_flags(cells_unique_claims: false)
          Current.reset
        end

        it 'does not call inspect_save_changes on save' do
          expect(Cells::InspectChanges).not_to receive(:new)
          instance.save!
        end

        it 'does not call inspect_destroy_changes on destroy' do
          expect(Cells::InspectChanges).not_to receive(:new)
          user.destroy!
        end
      end
    end

    context 'when cells are disabled' do
      before do
        allow(Gitlab.config.cell).to receive(:enabled).and_return(false)
      end

      it 'does not call inspect_save_changes on save' do
        expect(Cells::InspectChanges).not_to receive(:new)
        instance.save!
      end

      it 'does not call inspect_destroy_changes on destroy' do
        expect(Cells::InspectChanges).not_to receive(:new)
        user.destroy!
      end
    end
  end
end
