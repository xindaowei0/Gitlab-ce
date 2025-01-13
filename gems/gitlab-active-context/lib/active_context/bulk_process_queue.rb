# frozen_string_literal: true

module ActiveContext
  class BulkProcessQueue
    attr_reader :queue, :shard

    def initialize(queue, shard)
      @queue = queue
      @shard = shard
    end

    def process!
      references = queue.queued_items[shard]

      process_references(references) if references.any?
    end

    def process_references(references)
      # TODO: process
    end
  end
end
