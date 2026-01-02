# frozen_string_literal: true

require 'fast_spec_helper'

RSpec.describe Gitlab::WorkItems::Instrumentation::EventMappings, feature_category: :portfolio_management do
  describe 'ATTRIBUTE_MAPPINGS' do
    it 'has valid structure' do
      described_class::ATTRIBUTE_MAPPINGS.each do |mapping|
        expect(mapping).to have_key(:event)
        expect(mapping).to have_key(:key)
        expect(mapping[:key]).to be_a(String)

        expect(mapping[:event]).to satisfy do |event|
          event.is_a?(String) || event.respond_to?(:call)
        end
      end
    end

    describe 'callable events' do
      it 'correctly handles discussion_locked changes' do
        mapping = described_class::ATTRIBUTE_MAPPINGS.find { |m| m[:key] == 'discussion_locked' }

        expect(mapping).not_to be_nil
        expect(mapping[:event]).to respond_to(:call)

        expect(mapping[:event].call([false, true])).to eq(Gitlab::WorkItems::Instrumentation::EventActions::LOCK)
        expect(mapping[:event].call([true, false])).to eq(Gitlab::WorkItems::Instrumentation::EventActions::UNLOCK)
        expect(mapping[:event].call([false, false])).to eq(Gitlab::WorkItems::Instrumentation::EventActions::UNLOCK)
        expect(mapping[:event].call([true, true])).to eq(Gitlab::WorkItems::Instrumentation::EventActions::LOCK)
      end
    end
  end

  describe 'ASSOCIATION_MAPPINGS' do
    it 'has valid structure' do
      described_class::ASSOCIATION_MAPPINGS.each do |mapping|
        expect(mapping).to have_key(:event)
        expect(mapping).to have_key(:key)
        expect(mapping).to have_key(:compare)
        expect(mapping[:key]).to be_a(Symbol)
        expect(mapping[:compare]).to respond_to(:call)
      end
    end

    describe 'compare functions' do
      it 'correctly compares assignees' do
        mapping = described_class::ASSOCIATION_MAPPINGS.find { |m| m[:key] == :assignees }

        expect(mapping[:compare].call([1, 2], [1, 2])).to be false
        expect(mapping[:compare].call([1, 2], [2, 1])).to be true
        expect(mapping[:compare].call([], [1])).to be true
      end

      it 'correctly detects confidentiality enable' do
        mapping = described_class::ASSOCIATION_MAPPINGS.find do |m|
          m[:event] == Gitlab::WorkItems::Instrumentation::EventActions::CONFIDENTIALITY_ENABLE
        end

        expect(mapping[:compare].call(false, true)).to be true
        expect(mapping[:compare].call(true, false)).to be false
        expect(mapping[:compare].call(false, false)).to be false
        expect(mapping[:compare].call(true, true)).to be false
      end

      it 'correctly detects confidentiality disable' do
        mapping = described_class::ASSOCIATION_MAPPINGS.find do |m|
          m[:event] == Gitlab::WorkItems::Instrumentation::EventActions::CONFIDENTIALITY_DISABLE
        end

        expect(mapping[:compare].call(true, false)).to be true
        expect(mapping[:compare].call(false, true)).to be false
        expect(mapping[:compare].call(false, false)).to be false
        expect(mapping[:compare].call(true, true)).to be false
      end
    end
  end
end
