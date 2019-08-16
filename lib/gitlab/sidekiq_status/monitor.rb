# frozen_string_literal: true

module Gitlab
  module SidekiqStatus
    class Monitor < Daemon
      include ::Gitlab::Utils::StrongMemoize

      NOTIFICATION_CHANNEL = 'sidekiq:cancel:notifications'.freeze

      def start_working
        Rails.logger.info "Watching sidekiq monitor" # rubocop:disable Gitlab/RailsLogger

        ::Gitlab::Redis::SharedState.with do |redis|
          redis.subscribe(NOTIFICATION_CHANNEL) do |on|
            on.message do |channel, message|
              Rails.logger.info "Received #{message} on #{channel}..." # rubocop:disable Gitlab/RailsLogger
              execute_job_cancel(message)
            end
          end
        end
      end

      def self.cancel_job(jid)
        Gitlab::Redis::SharedState.with do |redis|
          redis.publish(NOTIFICATION_CHANNEL, jid)
        end
      end

      def self.mark_job_as_cancelled(jid)
        Sidekiq.redis {|c| c.setex("cancelled-#{jid}", 86400, 1) }
      end

      private

      def execute_job_cancel(jid)
        thread = Gitlab::SidekiqMiddleware::JobsThreads
          .interrupt(jid)

        if thread
          Rails.logger.info "Interrupted thread: #{thread} for #{jid}." # rubocop:disable Gitlab/RailsLogger
        else
          Rails.logger.info "Did not find thread for #{jid}." # rubocop:disable Gitlab/RailsLogger
        end
      end
    end
  end
end
