# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ::Gitlab::Database::Type::Cursor, feature_category: :database do
  subject(:type) { described_class.new }

  let(:cursor) { Gitlab::Database::Cursor.new(id_a: 0, id_b: 1) }
  let(:hash) { { 'id_a' => 0, 'id_b' => 1, 'ordering_key' => '00000000000000000000/00000000000000000001' } }
  let(:json) { '{"id_a":0,"id_b":1,"ordering_key":"00000000000000000000/00000000000000000001"}' }

  it 'allows nil database values' do
    expect(type.cast(nil)).to be_nil
  end

  it 'casts from Hash by calling Cursor.new' do
    expect(Gitlab::Database::Cursor).to receive(:new).with(hash)
    type.cast(hash)
  end

  it 'serializes by calling as_json' do
    expect(cursor).to receive(:as_json).and_call_original
    expect(type.serialize(cursor)).to eq(json)
  end

  it 'deserializes by calling Cursor.new' do
    expect(Gitlab::Database::Cursor).to receive(:new).with(hash)
    type.deserialize(json)
  end
end
