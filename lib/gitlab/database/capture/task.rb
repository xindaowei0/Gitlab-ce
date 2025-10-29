# frozen_string_literal: true

module Gitlab
  module Database
    # A background task that processes an in-memory queue of database queries
    module Capture
      class Task
        DATA_FORMAT_VERSION = 'v1'
        DEFAULT_CHUNK_MAX_STATEMENTS = 1000
        DEFAULT_QUEUE_MAX_SIZE = 10_000
        DEFAULT_SLEEP_TIME_SECONDS = 1.0

        attr_reader :database_name, :client_identifier
        attr_accessor :queue

        def initialize(database_name:)
          @alive = true
          @database_name = database_name
          @client_identifier = format('%08x', Zlib.crc32("#{Socket.gethostname}:#{Process.pid}"))
          @chunk_number = 0
          @statements = []
          @queue = ::Thread::SizedQueue.new(DEFAULT_QUEUE_MAX_SIZE)
          Tasks[database_name] = self
        end

        def processing?
          @alive
        end

        def push(statement)
          @queue.push(statement, timeout: 0) ||
            Gitlab::AppLogger.info(message: 'database capture task encountered queue full', **log_labels)
        rescue ClosedQueueError
          # Do nothing if the queue has already been closed
          nil
        end

        def call
          Gitlab::AppLogger.info(message: 'database capture task started', **log_labels)

          process_chunk while processing?
          process_chunk unless queue.empty?

          Gitlab::AppLogger.info(
            message: 'database capture task stopped',
            **log_labels(stop_reason: @stop_reason).compact
          )
        end

        def stop
          stop_working(reason: 'background task stopped')
        end

        private

        def chunk_max_statements
          DEFAULT_CHUNK_MAX_STATEMENTS
        end

        def process_chunk
          lsn = Gitlab::Database.database_base_models[database_name].connection.load_balancer.primary_write_location
          chunk_id = "#{DATA_FORMAT_VERSION}-#{database_name}-#{client_identifier}-#{@chunk_number}-#{lsn}"

          while (@alive && @statements.size < chunk_max_statements) || (!@alive && !queue.empty?)
            item = @queue.pop(timeout: DEFAULT_SLEEP_TIME_SECONDS)
            @statements << item unless item.nil?
          end

          return if @statements.empty?

          Gitlab::AppLogger.info(
            message: 'database capture processed a chunk',
            **log_labels(
              chunk_id: chunk_id,
              statements: @statements.size
            ).compact
          )
          @statements = []
          @chunk_number += 1
        end

        def log_labels(extra = {})
          extra.merge(
            client_identifier: client_identifier,
            database_name: database_name
          )
        end

        def stop_working(reason:)
          return unless @alive

          @stop_reason = reason
          @alive = false
          @queue.close
        end
      end
    end
  end
end
