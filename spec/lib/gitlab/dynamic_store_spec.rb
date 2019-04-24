# frozen_string_literal: true

require 'spec_helper'

describe Gitlab::DynamicStore do
  subject { described_class.new }

  it 'has a current store' do
    store = double(:store)
    subject.store = store
    expect(subject.store). to eq store
  end

  it '#with_store can set the current store and restore it after' do
    store = double(:store)

    subject.with_store(store) do
      expect(subject.store).to eq store
    end
    expect(subject.store).to eq nil
  end

  context 'with a default store' do
    let(:default_store) { double(:store) }

    subject { described_class.new(default_store: default_store) }

    it 'uses the default as a fallback when one is not set' do
      expect(subject.store).to eq default_store
    end
  end
end
