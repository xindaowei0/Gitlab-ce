# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Gitlab::Database::Cursor, feature_category: :database do
  let(:id_a) { 0 }
  let(:id_b) { 1 }
  let(:ordering_key) { '00000000000000000000/00000000000000000001' }

  subject(:cursor) { described_class.new(id_a: id_a, id_b: id_b) }

  describe '#initialize' do
    it 'sets the attributes correctly' do
      expect(cursor.columns).to eq({ 'id_a' => id_a, 'id_b' => id_b })
      expect(cursor.ordering_key).to eq(ordering_key)
    end
  end

  describe '#[]' do
    it 'returns the correct values for the given column' do
      expect(cursor[:id_a]).to eq(id_a)
      expect(cursor[:id_b]).to eq(id_b)
    end
  end

  describe '#[]=' do
    it 'sets the value for the given column and updates the ordering key' do
      cursor[:id_a] = 5
      expect(cursor[:id_a]).to eq(5)
      expect(cursor.ordering_key).to eq('00000000000000000005/00000000000000000001')
    end
  end

  describe '#<=>' do
    let(:other_cursor) { described_class.new(id_a: 1, id_b: 0) }

    it 'compares cursors based on their ordering keys' do
      expect(cursor <=> other_cursor).to eq(-1)
      expect(other_cursor <=> cursor).to eq(1)
      expect(cursor <=> cursor).to eq(0)
    end
  end

  describe '#values_at' do
    it 'returns the values for the given columns' do
      expect(cursor.values_at('id_a', 'id_b')).to eq([id_a, id_b])
    end
  end

  describe '#columns' do
    it 'returns the columns' do
      expect(cursor.columns).to eq({ 'id_a' => id_a, 'id_b' => id_b })
    end
  end

  describe '#as_json' do
    it 'returns a hash with columns and ordering key' do
      expect(cursor.as_json).to eq({ 'id_a' => id_a, 'id_b' => id_b, 'ordering_key' => ordering_key })
    end
  end
end
