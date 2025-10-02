# frozen_string_literal: true

RSpec.shared_examples 'cells unique model' do |type:, source_table:, unique_attributes:|
  it 'has the expected owner_type' do
    expect(described_class.cells_type).to eq(type)
  end

  it 'has the expected source_table' do
    expect(described_class.cells_source_table).to eq(source_table)
  end

  it 'has the expected unique attributes' do
    unique_attributes.each do |attr_name|
      expect(described_class.cells_unique_attributes).to have_key(attr_name)
    end
  end
end
