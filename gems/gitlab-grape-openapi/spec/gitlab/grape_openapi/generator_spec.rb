# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::GrapeOpenapi::Generator do
  let(:api_prefix) { '/api' }
  let(:api_version) { 'v1' }
  let(:base_path) { "#{api_prefix}/#{api_version}" }
  let(:api_classes) { [TestApis::UsersApi] }
  let(:generator) { described_class.new(api_classes) }

  describe '#generate' do
    subject(:spec) { generator.generate }

    it 'returns hash with correct keys' do
      expect(spec.keys).to contain_exactly(:servers, :paths, :components, :security)
    end

    it 'includes paths from API classes' do
      expect(spec[:paths]).to have_key("#{base_path}/users")
    end
  end

  describe '#paths' do
    subject(:paths) { generator.paths }

    it 'returns paths hash' do
      expect(paths).to be_a(Hash)
    end

    it 'includes operations from API classes' do
      expect(paths["#{base_path}/users"].keys).to contain_exactly('get', 'options', 'post')
    end
  end
end
