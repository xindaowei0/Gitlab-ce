# frozen_string_literal: true

require 'spec_helper'

RSpec.describe TokenAuthenticatableStrategies::Encrypted, feature_category: :system_access do
  let(:field) { 'token' }
  let(:encrypted_field) { 'token_encrypted' }
  let(:encrypted_option) { :required }
  let(:options) { { encrypted: encrypted_option } }
  let(:test_class) do
    Struct.new(:name, field, encrypted_field) do
      alias_method :read_attribute, :[]
    end
  end

  let(:original_token) { 'my-value' }
  let(:encrypted_token) do
    TokenAuthenticatableStrategies::EncryptionHelper.encrypt_token(original_token)
  end

  let(:encrypted_token_with_static_iv) do
    Gitlab::CryptoHelper.aes256_gcm_encrypt(original_token)
  end

  let(:instance) { test_class.new }

  subject(:strategy) do
    described_class.new(test_class, field, options)
  end

  describe '#token_fields' do
    it 'includes the encrypted field' do
      expect(strategy.token_fields).to contain_exactly(field, encrypted_field)
    end
  end

  describe '#find_token_authenticatable' do
    shared_examples 'finds the resource' do
      it 'finds the resource by cleartext' do
        expect(strategy.find_token_authenticatable(original_token))
          .to eq(instance)
      end
    end

    shared_examples 'does not find any resource' do
      it 'does not find any resource by cleartext' do
        expect(strategy.find_token_authenticatable(original_token))
          .to be_nil
      end
    end

    shared_examples 'finds the resource with/without setting require_prefix_for_validation' do
      let(:standard_runner_token_prefix) { 'GR1348941' }
      it_behaves_like 'finds the resource'

      context 'when a require_prefix_for_validation is provided' do
        let(:options) do
          super().merge(format_with_prefix: :format_with_prefix_method, require_prefix_for_validation: true)
        end

        before do
          allow(instance).to receive(:format_with_prefix_method).and_return(standard_runner_token_prefix)
        end

        it_behaves_like 'does not find any resource'

        context 'when token starts with prefix' do
          let(:original_token) { "#{standard_runner_token_prefix}plain_token" }

          it_behaves_like 'finds the resource'
        end
      end
    end

    context 'when encryption is required' do
      before do
        allow(test_class).to receive(:where)
          .and_return(test_class)
        allow(test_class).to receive(:find_by)
          .with(encrypted_field => [encrypted_token, encrypted_token_with_static_iv])
          .and_return(instance)
      end

      it_behaves_like 'finds the resource with/without setting require_prefix_for_validation'
    end

    context 'when encryption is optional' do
      let(:encrypted_option) { :optional }

      before do
        allow(test_class).to receive(:where)
          .and_return(test_class)
        allow(test_class).to receive(:find_by)
          .with(encrypted_field => [encrypted_token, encrypted_token_with_static_iv])
          .and_return(instance)
      end

      it_behaves_like 'finds the resource with/without setting require_prefix_for_validation'

      it 'uses insecure strategy when encrypted token cannot be found' do
        allow(strategy.send(:insecure_strategy))
          .to receive(:find_token_authenticatable)
          .and_return('plaintext resource')

        allow(test_class).to receive(:where)
          .and_return(test_class)
        allow(test_class).to receive(:find_by)
          .with(encrypted_field => [encrypted_token, encrypted_token_with_static_iv])
          .and_return(nil)

        expect(strategy.find_token_authenticatable('my-value'))
          .to eq 'plaintext resource'
      end
    end

    context 'when encryption is migrating' do
      let(:encrypted_option) { :migrating }

      before do
        allow(test_class).to receive(:where)
          .and_return(test_class)
        allow(test_class).to receive(:find_by)
          .with(field => original_token)
          .and_return(instance)
      end

      it_behaves_like 'finds the resource with/without setting require_prefix_for_validation'
    end
  end

  describe '#get_token' do
    context 'when encryption is required' do
      it 'returns decrypted token when an encrypted with static iv token is present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(Gitlab::CryptoHelper.aes256_gcm_encrypt('my-test-value'))

        expect(strategy.get_token(instance)).to eq 'my-test-value'
      end

      it 'returns decrypted token when an encrypted token is present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(encrypted_token)

        expect(strategy.get_token(instance)).to eq 'my-value'
      end
    end

    context 'when encryption is optional' do
      let(:encrypted_option) { :optional }

      it 'returns decrypted token when an encrypted token is present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(encrypted_token)

        expect(strategy.get_token(instance)).to eq 'my-value'
      end

      it 'returns decrypted token when an encrypted with static iv token is present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(Gitlab::CryptoHelper.aes256_gcm_encrypt('my-test-value'))

        expect(strategy.get_token(instance)).to eq 'my-test-value'
      end

      it 'returns the plaintext token when encrypted token is not present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(nil)

        allow(instance).to receive(:read_attribute)
          .with(field)
          .and_return('cleartext value')

        expect(strategy.get_token(instance)).to eq 'cleartext value'
      end
    end

    context 'when encryption is migrating' do
      let(:encrypted_option) { :migrating }

      it 'returns cleartext token when an encrypted token is present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(encrypted_token)

        allow(instance).to receive(:read_attribute)
          .with(field)
          .and_return('my-cleartext-value')

        expect(strategy.get_token(instance)).to eq 'my-cleartext-value'
      end

      it 'returns the cleartext token when encrypted token is not present' do
        allow(instance).to receive(:read_attribute)
          .with(encrypted_field)
          .and_return(nil)

        allow(instance).to receive(:read_attribute)
          .with(field)
          .and_return('cleartext value')

        expect(strategy.get_token(instance)).to eq 'cleartext value'
      end
    end
  end

  describe '#set_token' do
    context 'when encryption is required' do
      it 'writes encrypted token and returns it' do
        expect(instance).to receive(:[]=)
          .with(encrypted_field, encrypted_token)

        expect(strategy.set_token(instance, 'my-value')).to eq 'my-value'
      end
    end

    context 'when encryption is optional' do
      let(:encrypted_option) { :optional }

      it 'writes encrypted token and removes plaintext token and returns it' do
        expect(instance).to receive(:[]=)
          .with(encrypted_field, encrypted_token)
        expect(instance).to receive(:[]=)
          .with(field, nil)

        expect(strategy.set_token(instance, 'my-value')).to eq 'my-value'
      end
    end

    context 'when encryption is migrating' do
      let(:encrypted_option) { :migrating }

      it 'writes encrypted token and writes plaintext token' do
        expect(instance).to receive(:[]=)
          .with(encrypted_field, encrypted_token)
        expect(instance).to receive(:[]=)
          .with(field, 'my-value')

        expect(strategy.set_token(instance, 'my-value')).to eq 'my-value'
      end
    end
  end
end
