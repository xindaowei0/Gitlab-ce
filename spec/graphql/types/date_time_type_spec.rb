# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Types::DateTimeType, feature_category: :api do
  let(:error) { GraphQL::CoercionError }

  specify { expect(described_class.graphql_name).to eq('DateTime') }

  describe '::coerce_input' do
    subject(:coerce_input) { described_class.coerce_isolated_input(input) }

    context 'with a valid date time' do
      let(:input) { '2025-01-01T00:00:00Z' }
      let(:expected_output) { input.to_time }

      it 'successfully coerces the input' do
        expect(coerce_input).to eq(expected_output)
      end
    end

    context 'with a valid date' do
      let(:input) { '2025-01-01' }
      let(:expected_output) { input.to_time }

      it 'successfully coerces the input' do
        expect(coerce_input).to eq(expected_output)
      end
    end

    context 'with an invalid date time' do
      let(:input) { 'xxx' }
      let(:msg) { 'invalid date' }

      it 'raises a coerce_input error' do
        expect { coerce_input }.to raise_error(error, msg)
      end
    end
  end

  describe '::coerce_result' do
    subject(:coerce_result) { described_class.coerce_isolated_result(result) }

    context 'with a valid date time' do
      let(:result) { '2025-01-01T00:00:00Z'.to_time }
      let(:expected_output) { result.iso8601 }

      it 'successfully coerces the result' do
        expect(coerce_result).to eq(expected_output)
      end
    end

    context 'with a valid date' do
      let(:result) { '2025-01-01'.to_time }
      let(:expected_output) { result.iso8601 }

      it 'successfully coerces the result' do
        expect(coerce_result).to eq(expected_output)
      end
    end

    context 'with an invalid date time' do
      let(:result) { 'xxx' }
      let(:msg) { "undefined method `iso8601' for an instance of String" }

      it 'raises a coerce_result error' do
        expect { coerce_result }.to raise_error(error, msg)
      end
    end
  end
end
