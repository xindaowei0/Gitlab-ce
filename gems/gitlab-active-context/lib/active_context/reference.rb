# frozen_string_literal: true

module ActiveContext
  class Reference
    extend Concerns::ReferenceUtils
    extend Concerns::Preprocessor

    DELIMITER = '|'

    class_attribute :chunking_strategy
    self.chunking_strategy = Chunking::BaseStrategy.new

    class << self
      def deserialize(string)
        ref_klass(string)&.instantiate(string)
      end

      def instantiate(string)
        collection_id, routing, *args = deserialize_string(string)
        new(collection_id: collection_id, routing: routing, **args_to_hash(args))
      end

      def serialize(collection_id:, routing:, data:)
        new(collection_id: collection_id, routing: routing, **serialize_data(data)).serialize
      end

      def serialize_data
        raise NotImplementedError
      end

      def klass
        name.demodulize
      end

      def preprocess_references(refs)
        preprocess(refs)
      end
    end

    attr_reader :collection_id, :collection, :routing, :serialized_args

    def initialize(collection_id:, routing:, **serialized_args)
      @collection_id = collection_id.to_i
      @collection = ActiveContext::CollectionCache.fetch(@collection_id)
      @routing = routing
      @serialized_args = serialized_args.values
      init
    end

    def klass
      self.class.klass
    end

    def serialize
      self.class.join_delimited([collection_id, routing, *serialized_attributes].compact)
    end

    def init
      raise NotImplementedError
    end

    def serialized_attributes
      raise NotImplementedError
    end

    def as_indexed_json
      raise NotImplementedError
    end

    def as_chunked_json
      return @chunked_data if defined?(@chunked_data) && @chunked_data

      content = as_indexed_json
      self.class.chunking_strategy.chunk(self, content)
    end

    def operation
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

    def partition
      "#{partition_name}#{ActiveContext.adapter.separator}#{partition_number}"
    end

    def subidentifier(chunk_number: nil)
      [identifier, ActiveContext.adapter.separator, 'chunk', ActiveContext.adapter.separator, chunk_number].join
    end
  end
end
