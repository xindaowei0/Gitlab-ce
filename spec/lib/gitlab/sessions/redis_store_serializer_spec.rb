# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Sessions::RedisStoreSerializer, feature_category: :system_access do
  let(:hash) { { a: 1, b: 2 } }

  describe '.load' do
    let(:serialized) { Marshal.dump(hash) }

    subject(:load) { described_class.load(serialized) }

    context 'with hash value' do
      it 'unmarshal and returns hash' do
        expect(load).to eq(hash)
      end
    end

    context 'with ActiveSupport::Cache::Entry value' do
      let(:serialized) { Marshal.dump(ActiveSupport::Cache::Entry.new(hash)) }

      it 'unmarshal and returns hash' do
        expect(load).to eq(hash)
      end
    end

    context 'with unrecognized type' do
      let(:serialized) { Marshal.dump(%w[a b c]) }

      it 'tracks and raises an exception' do
        expect(Gitlab::ErrorTracking).to receive(:track_and_raise_exception).with(instance_of(NoMethodError))

        load
      end
    end
  end

  describe '.dump' do
    subject(:dump) { described_class.dump(hash) }

    it 'calls Marshal.dump' do
      expect(Marshal).to receive(:dump).with(hash)

      dump
    end

    it 'returns marshalled object' do
      expect(dump).to eq(Marshal.dump(hash))
    end
  end
end
