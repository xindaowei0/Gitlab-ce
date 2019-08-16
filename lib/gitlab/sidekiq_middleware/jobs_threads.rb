# frozen_string_literal: true

module Gitlab
  module SidekiqMiddleware
    class JobsThreads
      JOBS = {}
      MUTEX = Mutex.new

      def call(worker, job, queue)
        jid = job['jid']

        MUTEX.synchronize do
          JOBS[jid] = Thread.current
        end

        return if cancelled?(jid)

        yield
      ensure
        MUTEX.synchronize do
          JOBS.delete(jid)
        end
      end

      def self.interrupt(jid)
        MUTEX.synchronize do
          thread = JOBS[jid]
          break unless thread

          # TODO:
          # should we use different exception and make decision
          # what we do with retries?
          thread.raise(Interrupt)
          thread
        end
      end

      def cancelled?(jid)
        Sidekiq.redis {|c| c.exists("cancelled-#{jid}") }
      end
    end
  end
end
