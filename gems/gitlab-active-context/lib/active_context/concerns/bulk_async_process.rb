# frozen_string_literal: true

# rubocop: disable Scalability/CronWorkerContext -- TODO
module ActiveContext
  module Concerns
    module BulkAsyncProcess
      QUEUE_SLICE = 100
      MINIMUM_QUEUE_SIZE = 100

      extend ActiveSupport::Concern

      included do
        prepend ::Geo::SkipSecondary
        include ApplicationWorker
        include CronjobQueue
        include Search::Worker
      end

      def perform(*args)
        if args.empty?
          ActiveContext.raw_queues.each do |raw_queue|
            self.class.new.perform(raw_queue.class.to_s, raw_queue.shard)
          end
        else
          queue_class, shard = args
          queue = queue_class.safe_constantize

          BulkProcessQueue.new(queue, shard).process!

          self.class.new.perform(queue, shard) if queue.queue_size > MINIMUM_QUEUE_SIZE
        end
      end

      def log(message)
        logger.info(structured_payload(message: message))
      end

      def logger
        Elastic::IndexingControl.logger
      end
    end
  end
end
# rubocop: enable Scalability/CronWorkerContext
