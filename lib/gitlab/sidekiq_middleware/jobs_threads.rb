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

        yield
      ensure
        MUTEX.synchronize do
          JOBS.delete(jid)
        end
      end

      def self.interrupt(jid)
        MUTEX.synchronize do
          thread = JOBS[jid]
          return unless thread

          # TODO:
          # should we use different exception and make decision
          # what we do with retries? 
          thread.raise(Interrupt)
          thread
        end
      end
    end
  end
end
