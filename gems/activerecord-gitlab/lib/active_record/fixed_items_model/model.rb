# frozen_string_literal: true

module ActiveRecord
  module FixedItemsModel
    # Includes handy AR-like methods to models that have a fixed set
    # of items that are stored in code instead of the database.
    #
    # See ActiveRecord::FixedItemsModel::HasOne for reference
    # on how to build associations.
    #
    # A minimal example of such a model is:
    #
    # class StaticModel
    #   include ActiveModel::Model
    #   include ActiveModel::Attributes
    #   include ActiveRecord::FixedItemsModel::Model
    #
    #   ITEMS = [
    #     {
    #       id: 1,
    #       name: 'To do'
    #     }
    #   ]
    #
    #   attribute :id, :integer
    #   attribute :name, :string
    # end
    #
    # Usage:
    #
    # StaticModel.find(1)
    # StaticModel.where(name: 'To do')
    # StaticModel.find_by(name: 'To do')
    # StaticModel.all
    #
    module Model
      extend ActiveSupport::Concern

      class_methods do
        # Caches created instances for fast retrieval used in associations.
        def find(id)
          find_instances[id] ||= self::ITEMS.find { |item| item[:id] == id }&.then do |item_data|
            new(item_data)
          end
        end

        def all
          self::ITEMS.map { |data| new(data) }
        end

        def where(**conditions)
          all.select { |item| item.matches?(conditions) }
        end

        def find_by(**conditions)
          all.find { |item| item.matches?(conditions) }
        end
      end

      included do
        class_attribute :find_instances, default: []

        def matches?(conditions)
          conditions.all? do |attribute, value|
            if value.is_a?(Array)
              value.include?(public_send(attribute))
            else
              public_send(attribute) == value
            end
          end
        end

        def inspect
          "#<#{self.class} #{attributes.map { |k, v| "#{k}: #{v.inspect}" }.join(', ')}>"
        end
      end
    end
  end
end
