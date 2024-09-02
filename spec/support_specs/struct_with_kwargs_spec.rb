# frozen_string_literal: true

require 'fast_spec_helper'

RSpec.describe StructWithKwargs, feature_category: :tooling do
  context 'with lack of keyword_init: true' do
    subject(:struct) { Struct.new(:foo) }

    before do
      stub_const('TEST_STRUCT', struct)
    end

    it { is_expected.to include(described_class::KwargsCheck) }

    it 'accepts plain values' do
      expect(struct.new(23)).to have_attributes(foo: 23)
    end

    it 'accepts hash' do
      expect(struct.new({ foo: 23 })).to have_attributes(foo: { foo: 23 })
    end

    it 'raises with kwargs' do
      expect { struct.new(foo: 23) }
        .to raise_error(RuntimeError, /Passing only keyword arguments to TEST_STRUCT#initialize/)
    end
  end

  context 'with Struct.new(..., keyword_init: true)' do
    subject(:struct) { Struct.new(:foo, keyword_init: true) }

    before do
      stub_const('TEST_STRUCT', struct)
    end

    it { is_expected.not_to include(described_class::KwargsCheck) }

    it 'accepts kwargs or hash', :aggregate_failures do
      expect(struct.new(foo: 23)).to have_attributes(foo: 23)
      expect(struct.new({ foo: 23 })).to have_attributes(foo: 23)
    end
  end
end
