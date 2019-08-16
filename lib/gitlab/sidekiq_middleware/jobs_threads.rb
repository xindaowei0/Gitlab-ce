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

        puts 'X'*100
        puts jid
        puts 'Y'*100
        return if cancelled?(jid)
        puts 'Z'*100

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

      def cancelled?(jid)
#         return false

        test = Sidekiq.redis {|c| c.exists("cancelled-#{jid}") }
        print "jid: #{jid}  cancelled? : "
        puts test
        test
      end
    end
  end
end
