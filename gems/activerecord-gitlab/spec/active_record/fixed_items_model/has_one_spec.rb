# frozen_string_literal: true

require 'spec_helper'

RSpec.describe ActiveRecord::FixedItemsModel::HasOne, feature_category: :shared do
  before do
    stub_const('TestStaticModel', Class.new do
      include ActiveModel::Model
      include ActiveModel::Attributes
      include ActiveRecord::FixedItemsModel::Model

      attribute :id, :integer
      attribute :name, :string
    end)

    stub_const('TestStaticModel::ITEMS', [
      { id: 1, name: 'Item 1' },
      { id: 2, name: 'Item 2' },
      { id: 3, name: 'Item 3' }
    ].freeze)

    stub_const('TestRecord', Class.new do
      include ActiveRecord::FixedItemsModel::HasOne

      attr_accessor :static_item_id

      def reset
        # Mock reset method
        @static_item = nil
        self
      end

      belongs_to_fixed_items :static_item, fixed_items_class: TestStaticModel
    end)
  end

  let(:record) { TestRecord.new }

  describe '#belongs_to_static' do
    it 'defines a getter method' do
      expect(record).to respond_to(:static_item)
    end

    it 'defines a setter method' do
      expect(record).to respond_to(:static_item=)
    end

    it 'defines a query method' do
      expect(record).to respond_to(:static_item?)
    end
  end

  describe 'getter method' do
    it 'returns nil when foreign key is nil' do
      expect(record.static_item).to be_nil
    end

    it 'returns the correct static item when foreign key is set' do
      record.static_item_id = 2
      expect(record.static_item.name).to eq('Item 2')
    end

    it 'caches the result' do
      record.static_item_id = 1
      expect(TestStaticModel).to receive(:find).once.and_call_original
      2.times { record.static_item }
    end
  end

  describe 'setter method' do
    it 'sets the foreign key when assigning a static item' do
      static_item = TestStaticModel.find(3)
      record.static_item = static_item
      expect(record.static_item_id).to eq(3)
    end

    it 'sets the foreign key to nil when assigning nil' do
      record.static_item_id = 1
      record.static_item = nil
      expect(record.static_item_id).to be_nil
    end

    it 'clears the cache when setting a new value' do
      record.static_item_id = 1
      record.static_item # cache the value
      record.static_item = TestStaticModel.find(2)
      expect(TestStaticModel).to receive(:find).once.and_call_original
      record.static_item # should refetch the object
    end
  end

  describe 'query method' do
    it 'returns true when foreign key is present' do
      record.static_item_id = 1
      expect(record.static_item?).to be true
    end

    it 'returns false when foreign key is nil' do
      record.static_item_id = nil
      expect(record.static_item?).to be false
    end
  end

  describe '#reset' do
    it 'clears the cache when reloading' do
      record.static_item_id = 1
      record.static_item # cache the value
      expect(TestStaticModel).to receive(:find).once.and_call_original
      record.reset
      record.static_item # should refetch the object
    end
  end
end
