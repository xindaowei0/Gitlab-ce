# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Encryption::KeyProviderService, feature_category: :database do
  using RSpec::Parameterized::TableSyntax

  describe 'supported key providers' do
    def wrap_secrets(secrets)
      secrets.map do |secret|
        ActiveRecord::Encryption::Key.new(secret)
      end
    end

    def derive_secrets(secrets)
      secrets.map do |secret|
        ActiveRecord::Encryption::Key.new(ActiveRecord::Encryption.key_generator.derive_key_from(secret))
      end
    end

    # rubocop:disable Layout/LineLength -- We cannot break lines when using RSpec::Parameterized::TableSyntax
    where(:key_type, :expected_key_provider_class, :expected_keys) do
      :db_key_base | ActiveRecord::Encryption::KeyProvider | wrap_secrets(Settings.db_key_base_keys)
      :db_key_base_truncated | ActiveRecord::Encryption::KeyProvider | wrap_secrets(Settings.db_key_base_keys_32_bytes)
      :db_key_base_32 | ActiveRecord::Encryption::KeyProvider | wrap_secrets(Settings.db_key_base_keys_truncated)
      :active_record_encryption_primary_key | ActiveRecord::Encryption::DerivedSecretKeyProvider | derive_secrets(ActiveRecord::Encryption.config.primary_key)
      :active_record_encryption_deterministic_key | ActiveRecord::Encryption::DerivedSecretKeyProvider | derive_secrets(ActiveRecord::Encryption.config.deterministic_key)
    end
    # rubocop:enable Layout/LineLength

    with_them do
      subject(:service) { described_class.new(key_type) }

      describe '#key_provider' do
        it 'instantiates the expected key provider' do
          expect(service.key_provider)
            .to be_a(expected_key_provider_class)
        end
      end

      describe '@keys' do
        it 'instantiates ActiveRecord::Encryption::Key keys' do
          provider_keys = service.key_provider.instance_variable_get(:@keys)

          expect(provider_keys)
            .to all(be_a(ActiveRecord::Encryption::Key))
        end

        it 'instantiates with the expected keys' do
          provider_secrets = service.key_provider.instance_variable_get(:@keys).map(&:secret)

          expect(provider_secrets)
            .to eq(expected_keys.map(&:secret))
        end
      end

      describe '#encryption_key' do
        it 'returns the last key' do
          expect(service.encryption_key.secret)
            .to eq(expected_keys.last.secret)
        end

        it 'includes a public tag referencing the key' do
          expect(service.encryption_key.public_tags.encrypted_data_key_id)
            .to eq(service.encryption_key.id)
        end
      end

      describe '#decryption_keys' do
        it 'returns all keys by default' do
          expect(service.decryption_keys.map(&:secret))
            .to eq(expected_keys.map(&:secret))
        end

        context 'when passed an object that is not a ActiveRecord::Encryption::Message' do
          it 'returns all keys' do
            expect(service.decryption_keys(Object.new).map(&:secret))
              .to eq(expected_keys.map(&:secret))
          end
        end

        context 'when passed a ActiveRecord::Encryption::Message object' do
          let(:encrypted_message) { ActiveRecord::Encryption::Message.new }

          it 'delegates to #key_provider' do
            expect(service.key_provider).to receive(:decryption_keys).with(encrypted_message)

            service.decryption_keys(encrypted_message)
          end
        end
      end
    end

    describe '#initialize with a :key_provider argument' do
      let(:key_provider_class) { ActiveRecord::Encryption::EnvelopeEncryptionKeyProvider }

      subject(:service) { described_class.new(key_provider: key_provider_class.new) }

      it 'instantiates the expected key provider' do
        expect(service.key_provider)
          .to be_a(key_provider_class)
      end
    end
  end
end
