# frozen_string_literal: true

require 'active_support/core_ext/string/inflections'
require 'active_support/core_ext/module/delegation'
require 'connection_pool'
require 'pg'
require 'zeitwerk'
require 'active_record'
loader = Zeitwerk::Loader.for_gem
loader.setup
# tgao 1
# ActiveContext.configure

module ActiveContext
  def self.configure(...)
    ActiveContext::Config.configure(...)
  end

  def self.adapter
    puts "Debugger should stop here"
    debugger
    ActiveContext::Adapter.current
  end

  def self.queues
    ActiveContext::Queues.queues
  end

  def self.raw_queues
    ActiveContext::Queues.raw_queues
  end

  def self.track!(*objects, collection: nil, queue: nil)
    ActiveContext::Tracker.track!(*objects, collection: collection, queue: queue)
  end

  def self.execute_all_queues!
    raw_queues.each { |q| BulkProcessQueue.process!(q.class, q.shard) }
  end
end

# tgao2
# ActiveContext.configure do |config|
#   config.enabled = true
#   config.indexing_enabled = true
# end
