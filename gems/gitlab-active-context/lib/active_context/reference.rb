# frozen_string_literal: true

module ActiveContext
  class Reference
    extend Concerns::ReferenceUtils

    DELIMITER = '|'
    PRELOAD_BATCH_SIZE = 1_000

    class << self
      def deserialize(string)
        ref_klass(string)&.instantiate(string)
      end

      def instantiate(string)
        new(*deserialize_string(string))
      end

      def preload(refs)
        refs.group_by(&:class).each do |klass, class_refs|
          class_refs.each_slice(PRELOAD_BATCH_SIZE) do |group_slice|
            klass.preload_refs(group_slice)
          end
        end

        refs
      end

      def serialize(collection_id, routing, data)
        new(collection_id, routing, *serialize_data(data)).serialize
      end

      def serialize_data
        raise NotImplementedError
      end

      def preload_refs(refs)
        refs
      end

      def klass
        name.demodulize
      end
    end

    attr_reader :collection_id, :collection, :routing, :serialized_args

    def initialize(collection_id, routing, *serialized_args)
      @collection_id = collection_id.to_i
      @collection = Ai::ActiveContext::Collection.find_by_id(collection_id)
      @routing = routing
      @serialized_args = serialized_args
      init
    end

    def klass
      self.class.klass
    end

    def serialize
      self.class.join_delimited([collection_id, routing, serialize_arguments].flatten.compact)
    end

    def init
      raise NotImplementedError
    end

    def serialize_arguments
      raise NotImplementedError
    end

    def as_indexed_json
      raise NotImplementedError
    end

    def operation
      raise NotImplementedError
    end

    def partition_name
      raise NotImplementedError
    end

    def identifier
      raise NotImplementedError
    end

    def partition_name
      collection.name
    end

    def partition_number
      collection.partition_for(routing)
    end
  end
end
