# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Sessions::RedisStore, feature_category: :cell do
  subject(:instance) { described_class.new(Rails.application) }

  describe '#generate_sid' do
    context 'when session store config file exists' do
      let(:prefix) { 'custom_prefix_' }
      let(:config) { { session_cookie_token_prefix: prefix } }

      before do
        allow(File).to receive(:exist?).with(Rails.root.join("config/session_store.yml")).and_return(true)
        allow(Rails.application).to receive(:config_for).and_return(config)
      end

      it 'generates sid that is prefixed with the configured prefix' do
        generated_sid = instance.generate_sid
        expect(generated_sid).to be_a Rack::Session::SessionId
        expect(generated_sid.public_id).to start_with prefix
        expect(generated_sid.public_id).to match(/_[a-z0-9]{32}$/)
      end
    end

    context 'when session store config file does not exist' do
      before do
        allow(File).to receive(:exist?).with(Rails.root.join("config/session_store.yml")).and_return(false)
      end

      it 'generates sid that is not prefixed' do
        generated_sid = instance.generate_sid
        expect(generated_sid).to be_a Rack::Session::SessionId
        expect(generated_sid.public_id).to match(/^[a-z0-9]{32}$/)
      end
    end
  end
end
