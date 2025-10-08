# frozen_string_literal: true

module Cells
  class InspectChanges
    class Visit
      extend Forwardable

      attr_reader :record

      def_delegators :@map, :[], :[]=, :filter_map

      def initialize(new_record)
        @record = new_record
        @map = {}
      end
    end

    attr_reader :record

    def initialize(new_record, destroy: false)
      @record = new_record
      @destroy = destroy
    end

    def inspect_changes
      return if !record.is_a?(Unique) || inspected

      prepare_inspecting

      inspect_record
      inspect_associations

      if TransactionCallback.visited
        # There's an actual transaction, and TransactionCallback will
        # handle this case right before committing
      else
        # Since the transaction is optimized away, TransactionCallback
        # cannot handle this case, and we can just assume changes are
        # going to be made, we treat this as if before_commit_all
        Unique.claim_and_commit(visited)
      end
    end

    private

    def visited
      @visited ||= TransactionCallback.visited || {}
    end

    def inspect_changes_key
      @inspect_changes_key ||= [record.class.table_name, record.id]
    end

    def inspected
      visited[inspect_changes_key]
    end

    def prepare_inspecting
      visited[inspect_changes_key] = Visit.new(record)
    end

    def inspect_record
      if destroying?
        inspect_deleted_attributes
      else
        inspect_saved_changes
      end
    end

    def destroying?
      @destroy
    end

    def inspect_deleted_attributes
      record.class.cells_unique_attributes.each_key do |column|
        inspected[column.to_s] = [record.attribute_in_database(column)]
      end
    end

    def inspect_saved_changes
      record.saved_changes.each do |column, (old_value, new_value)|
        if record.class.cells_unique_attributes[column.to_sym] # rubocop:disable Style/Next -- I think this is more clear
          # new_value in GpgKey is transformed into upcase, which
          # mismatches with what we're storing in the database
          new_value = record.attribute_in_database(column)
          inspected[column] = [old_value, new_value]
        end
      end
    end

    def inspect_associations
      # We know the following associations will be deleted yet the hooks
      # won't be called, so we laod it at once and inspect the changes
      # as if they would get changed.
      preload_nested_associations(record) if destroying?

      record.class.reflect_on_all_associations.each do |reflection|
        association_proxy = record.association(reflection.name)

        if association_proxy.loaded? # rubocop:disable Style/IfUnlessModifier -- I think this is more clear
          inspect_loaded_associations(association_proxy)
        end
      end
    end

    def inspect_loaded_associations(association_proxy)
      Array.wrap(association_proxy.target).each do |association_record|
        InspectChanges.new(association_record, destroy: destroying?).inspect_changes
      end
    end

    def preload_nested_associations(record)
      ActiveRecord::Associations::Preloader.new(
        records: [record],
        associations: lookup_associations(record.class)
      ).call
    end

    def lookup_associations(model)
      model.cells_unique_has_many_associations.map do |name|
        { name => lookup_associations(reflect_association_model(model, name)) }
      end
    end

    def reflect_association_model(model, name)
      model.reflect_on_association(name).class_name.constantize
    end
  end
end
