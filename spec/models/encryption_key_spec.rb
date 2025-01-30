# frozen_string_literal: true

require 'spec_helper'

RSpec.describe EncryptionKey, feature_category: :system_access do
  describe '.secrets_file_keys' do
    include_context 'with fake credentials'

    context 'with all key types present' do
      let(:fake_credentials) do
        {
          'db_key_base' => 'foo',
          'active_record_encryption_primary_key' => ['bar'],
          'active_record_encryption_deterministic_key' => 'baz',
          'unknown_key' => 'unknown_value'
        }
      end

      it 'returns a hash with the key types and the corresponding secrets as arrays' do
        expect(described_class.secrets_file_keys).to eq(
          db_key_base: ['foo'],
          active_record_encryption_primary_key: ['bar'],
          active_record_encryption_deterministic_key: ['baz']
        )
      end
    end

    context 'with some key types missing' do
      let(:fake_credentials) do
        {
          'db_key_base' => 'foo',
          'active_record_encryption_primary_key' => nil,
          'active_record_encryption_deterministic_key' => '',
          'unknown_key' => 'unknown_value'
        }
      end

      it 'returns a hash with the key types and the corresponding secrets as arrays' do
        expect(described_class.secrets_file_keys).to eq(
          db_key_base: ['foo'],
          active_record_encryption_primary_key: [],
          active_record_encryption_deterministic_key: []
        )
      end
    end
  end

  describe '.populate!' do
    before do
      allow(described_class).to receive(:table_exists?).and_return(table_exists?)
    end

    context 'when the table does not exist' do
      let(:table_exists?) { false }

      it 'does nothing' do
        expect { described_class.populate! }.not_to change { described_class.count }
      end
    end

    context 'when the table exists' do
      let(:table_exists?) { true }

      before do
        allow(described_class).to receive(:secrets_file_keys)
          .and_return(described_class.key_types.keys.index_by(&:itself))
      end

      it 'creates missing keys' do
        expect(described_class.count).to eq(0)

        described_class.populate!

        expect(described_class.count).to eq(described_class.secrets_file_keys.count)
      end
    end
  end
end
