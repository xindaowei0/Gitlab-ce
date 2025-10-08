# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Cells::InspectChanges, feature_category: :cell do
  let(:user) { create(:user) }
  let(:inspector) { described_class.new(user, destroy: destroy) }
  let(:destroy) { false }

  let(:dummy_class) do
    Class.new(ActiveRecord::Base) do
      def self.name
        'Namespace::ClassName'
      end

      self.table_name = 'users'
      include Cells::Unique

      cells_unique_attribute :name,
        type: Cells::Unique::BUCKET_TYPE::UNSPECIFIED
      cells_unique_attribute :email,
        type: Cells::Unique::BUCKET_TYPE::UNSPECIFIED

      def attribute_in_database(column)
        public_send(column)
      end
    end
  end

  describe '#inspect_changes' do
    context 'when record is not Unique' do
      let_it_be(:project) { create(:project) }
      let(:inspector) { described_class.new(project) }

      it 'returns without processing' do
        expect(Cells::TransactionCallback).not_to receive(:visited)
        inspector.inspect_changes
      end
    end

    context 'when record is Unique but already inspected' do
      before do
        visited = { ['users', user.id] => { 'name' => %w[Old New] } }
        allow(Cells::TransactionCallback).to receive(:visited).and_return(visited)
      end

      it 'returns without reprocessing' do
        expect(inspector).not_to receive(:inspect_record)
        inspector.inspect_changes
      end
    end

    context 'when record needs inspection' do
      before do
        allow(Cells::TransactionCallback).to receive(:visited).and_return(visited)
      end

      context 'with transaction' do
        let(:visited) { {} }

        it 'adds record to visited without calling claim_and_commit' do
          expect(Cells::Unique).not_to receive(:claim_and_commit)

          inspector.inspect_changes

          expect(visited.keys).to match_array([
            ['users', user.id],
            ['emails', user.email_ids.first],
            ['organizations', user.organization_id]
          ])
        end
      end

      context 'without transaction' do
        let(:visited) { nil }

        it 'calls claim_and_commit' do
          expect(Cells::Unique).to receive(:claim_and_commit).at_least(:once)
          inspector.inspect_changes
        end
      end
    end
  end

  describe 'change tracking' do
    context 'with associations' do
      before do
        allow(Cells::TransactionCallback).to receive(:visited).and_return(nil)
        allow(Cells::Unique).to receive(:claim_and_commit)
      end

      context 'when loaded associations' do
        before do
          create(:email, user: user)
          create(:email, user: user)
        end

        it 'recursively inspects associations' do
          inspector.inspect_changes

          visited = inspector.send(:visited)
          expect(visited.keys).to include(['users', user.id])
          # expect(visited.keys).to include(['emails', user.email_ids.first]) TODO
          # expect(visited.keys).to include(['emails', user.email_ids.second]) TODO
        end
      end

      context 'with unloaded associations' do
        let!(:email) { create(:email, user: user) }

        before do
          user.reload # Ensure association is not loaded
        end

        it 'skips unloaded associations' do
          inspector.inspect_changes

          visited = inspector.send(:visited)
          expect(visited.keys).to eq([['users', user.id]])
        end
      end
    end

    context 'without associations' do
      let(:user) { dummy_class.new(name: 'John', email: 'john@example.com') }

      before do
        allow(Cells::TransactionCallback).to receive(:visited).and_return(nil)
        allow(Cells::Unique).to receive(:claim_and_commit)
      end

      context 'with saved changes' do
        before do
          allow(user).to receive(:saved_changes).and_return(
            {
              'name' => %w[Jane John],
              'email' => ['jane@example.com',
                'john@example.com'],
              'age' => [29, 30]
            })
        end

        it 'tracks only unique attribute changes' do
          inspector.inspect_changes

          inspected = inspector.send(:inspected)
          expect(inspected['name']).to eq(%w[Jane John])
          expect(inspected['email']).to eq(['jane@example.com', 'john@example.com'])
          expect(inspected['age']).to be_nil
        end
      end

      context 'with destroyed record' do
        let(:destroy) { true }

        it 'tracks deleted attribute values' do
          inspector.inspect_changes

          inspected = inspector.send(:inspected)
          expect(inspected['name']).to eq(['John'])
          expect(inspected['email']).to eq(['john@example.com'])
        end
      end
    end
  end

  describe 'special cases' do
    before do
      allow(Cells::TransactionCallback).to receive(:visited).and_return(nil)
      allow(Cells::Unique).to receive(:claim_and_commit)
    end

    context 'with GpgKey transformation' do
      let(:gpg_key) { create(:gpg_key) }
      let(:inspector) { described_class.new(gpg_key) }

      it 'uses actual stored value after transformation' do
        expect(gpg_key.fingerprint).to eq(GpgHelpers::User1.fingerprint)

        gpg_key.update!(key: GpgHelpers::User2.public_key)

        inspector.inspect_changes

        inspected = inspector.send(:inspected)
        expect(inspected['fingerprint']).to match_array(
          [GpgHelpers::User1.fingerprint.downcase, GpgHelpers::User2.fingerprint.downcase]
        )
      end
    end

    context 'with nil association' do
      before do
        user.user_detail # Load nil association
      end

      it 'handles gracefully' do
        expect { inspector.inspect_changes }.not_to raise_error
      end
    end
  end
end
