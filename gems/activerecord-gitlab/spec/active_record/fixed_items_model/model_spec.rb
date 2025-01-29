# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveRecord::FixedItemsModel::Model, feature_category: :shared do
  before do
    stub_const('TestStaticModel', Class.new do
      include ActiveModel::Model
      include ActiveModel::Attributes
      include ActiveRecord::FixedItemsModel::Model

      attribute :id, :integer
      attribute :name, :string
      attribute :category
    end)

    stub_const('TestStaticModel::ITEMS', [
      { id: 1, name: 'Item 1', category: :a },
      { id: 2, name: 'Item 2', category: :b },
      { id: 3, name: 'Item 3', category: :a }
    ].freeze)
  end

  describe '.find' do
    it 'returns the correct item by id' do
      item = TestStaticModel.find(2)
      expect(item.name).to eq('Item 2')
    end

    it 'returns nil for non-existent id' do
      expect(TestStaticModel.find(999)).to be_nil
    end

    it 'caches the found instance' do
      item1 = TestStaticModel.find(1)
      item2 = TestStaticModel.find(1)
      expect(item1).to be(item2)
    end
  end

  describe '.all' do
    it 'returns all items' do
      expect(TestStaticModel.all.map(&:id)).to eq([1, 2, 3])
    end
  end

  describe '.where' do
    it 'returns items matching the conditions' do
      items = TestStaticModel.where(category: :a)
      expect(items.map(&:id)).to eq([1, 3])
    end

    it 'returns empty array when no items match' do
      expect(TestStaticModel.where(category: :c)).to be_empty
    end

    it 'handles multiple conditions' do
      items = TestStaticModel.where(category: :a, name: 'Item 1')
      expect(items.map(&:id)).to eq([1])
    end

    it 'handles array conditions' do
      items = TestStaticModel.where(category: [:a, :b])
      expect(items.map(&:id)).to eq([1, 2, 3])
    end
  end

  describe '.find_by' do
    it 'returns the first item matching the conditions' do
      item = TestStaticModel.find_by(category: :a)
      expect(item.id).to eq(1)
    end

    it 'returns nil when no items match' do
      expect(TestStaticModel.find_by(category: :c)).to be_nil
    end
  end

  describe '#matches?' do
    let(:item) { TestStaticModel.find(1) }

    it 'returns true when all conditions match' do
      expect(item.matches?(category: :a, name: 'Item 1')).to be true
    end

    it 'returns false when any condition does not match' do
      expect(item.matches?(category: :b, name: 'Item 1')).to be false
    end

    it 'handles array conditions' do
      expect(item.matches?(category: [:a, :b])).to be true
      expect(item.matches?(category: [:b, :c])).to be false
    end
  end

  describe '#inspect' do
    it 'returns a string representation of the object' do
      item = TestStaticModel.find(1)
      expect(item.inspect).to eq('#<TestStaticModel id: 1, name: "Item 1", category: :a>')
    end
  end
end
