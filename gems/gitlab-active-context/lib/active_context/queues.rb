# frozen_string_literal: true

module ActiveContext
  class Queues
    def self.queues
      Set.new(@queues ||= [])
    end

    def self.raw_queues
      @raw_queues ||= []
    end

    def self.register!(key, shards:)
      @raw_queues ||= []
      @queues = Set.new(@queues || [])

      @queues.add(key)
      shards.times do |shard|
        @raw_queues << "#{key}:#{shard}"
      end
    end
  end
end
