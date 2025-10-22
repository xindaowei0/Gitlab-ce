# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Cells::Claimable, feature_category: :cell do
  let_it_be(:user) { create(:user) }
  let(:test_klass) { ::User }

  describe 'configuration' do
    it 'sets and retrieves cell configuration' do
      test_klass.cells_claims_metadata(subject_type: :user, source_type: :rails_table_users)
      test_klass.cells_claims_attribute(:email, type: :string)
      test_klass.cells_claims_attribute(:username, type: :string)

      expect(test_klass.cells_claims_subject_type).to eq(:user)
      expect(test_klass.cells_claims_source_type).to eq(:rails_table_users)
      expect(test_klass.cells_claims_attributes).to eq(email: { type: :string }, username: { type: :string })
    end

    it 'uses default subject_key when not provided' do
      test_klass.cells_claims_metadata(subject_type: :user, source_type: :rails_table_users)

      expect(test_klass.cells_claims_subject_key).to eq(:organization_id)
    end

    it 'allows custom subject_key' do
      test_klass.cells_claims_metadata(
        subject_type: :user,
        subject_key: :custom_id,
        source_type: :rails_table_users
      )

      expect(test_klass.cells_claims_subject_key).to eq(:custom_id)
    end

    it 'derives source_type from table_name when not provided' do
      allow(test_klass).to receive(:table_name).and_return('users')
      test_klass.cells_claims_metadata(subject_type: :user)

      expect(test_klass.cells_claims_source_type).to eq(
        Gitlab::Cells::TopologyService::Claims::V1::Source::Type::RAILS_TABLE_USERS
      )
    end
  end

  describe 'callbacks' do
    let(:instance) { build(:user) }
    let(:transaction_record) { instance_double(Cells::TransactionRecord) }

    before do
      allow(Cells::TransactionRecord).to receive(:current_transaction)
        .with(instance.connection)
        .and_return(transaction_record)
    end

    describe '#cells_claims_save_changes' do
      context 'when transaction record exists' do
        context 'when creating a new record' do
          it 'creates claims for all configured attributes' do
            instance.email = 'new@example.com'
            instance.username = 'newuser'

            expect(transaction_record).to receive(:create_record).once.with(
              {
                bucket: { type: 0, value: 'newuser' },
                source: { type: 1, rails_primary_key_id: be_a(Integer) },
                subject: { type: 4, id: instance.organization_id }
              }
            )
            expect(transaction_record).to receive(:create_record).once.with(
              {
                bucket: { type: 0, value: 'new@example.com' },
                source: { type: 2, rails_primary_key_id: be_a(Integer) },
                subject: { type: 4, id: be_a(Integer) }
              }
            )

            instance.save!
          end
        end

        context 'when updating an existing record' do
          let(:instance) { user }

          it 'destroys old claim and creates new claim when attribute changes' do
            old_username = instance.username
            new_username = generate(:username)

            expect(transaction_record)
            .to receive(:destroy_record).with(a_hash_including(bucket: { type: 0, value: old_username }))
            expect(transaction_record)
              .to receive(:create_record).with(a_hash_including(bucket: { type: 0, value: new_username }))

            instance.update!(username: new_username)
          end

          it 'does not process unchanged attributes' do
            expect(transaction_record).not_to receive(:destroy_record)
            expect(transaction_record).not_to receive(:create_record)

            instance.save!
          end

          it 'only destroys claim when attribute changes to nil' do
            old_username = instance.username

            expect(transaction_record)
              .to receive(:destroy_record).with(hash_including(bucket: { type: 0, value: old_username }))
            expect(transaction_record).not_to receive(:create_record)

            instance.update_attribute(:username, nil)
          end
        end
      end

      context 'when transaction record does not exist' do
        before do
          allow(Cells::TransactionRecord).to receive(:current_transaction).and_return(nil)
        end

        it 'does not process claims' do
          expect(transaction_record).not_to receive(:create_record)
          expect(transaction_record).not_to receive(:destroy_record)

          instance.save!
        end
      end
    end

    describe '#cells_claims_destroy_changes' do
      let(:instance) { user }

      context 'when transaction record exists' do
        it 'destroys claims for all configured attributes' do
          old_username = instance.username
          old_email = instance.email

          expect(transaction_record)
            .to receive(:destroy_record).with(a_hash_including(bucket: { type: 0, value: old_username }))
          expect(transaction_record)
            .to receive(:destroy_record).with(a_hash_including(bucket: { type: 0, value: old_email }))

          instance.destroy!
        end
      end

      context 'when transaction record does not exist' do
        before do
          allow(Cells::TransactionRecord).to receive(:current_transaction).and_return(nil)
        end

        it 'does not process claims' do
          expect(transaction_record).not_to receive(:destroy_record)

          instance.destroy!
        end
      end
    end
  end

  describe '#cells_claims_default_metadata' do
    let(:instance) { user }

    before do
      allow(instance.class).to receive_messages(
        cells_claims_subject_type: :user,
        cells_claims_subject_key: :organization_id,
        cells_claims_source_type: :users
      )
      allow(instance).to receive(:organization_id).and_return(123)
    end

    it 'returns metadata with subject and source information' do
      metadata = instance.send(:cells_claims_default_metadata)

      expect(metadata).to eq({
        subject: { type: :user, id: 123 },
        source: { type: :users, rails_primary_key_id: instance.id }
      })
    end
  end
end
