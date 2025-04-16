# frozen_string_literal: true

module RuboCop
  module Cop
    # Cop that detects use of randomized cron expressions for sidekiq-cron.
    #
    # See:
    # - https://gitlab.com/gitlab-com/request-for-help/-/issues/2642
    # - https://gitlab.com/gitlab-com/gl-infra/production-engineering/-/issues/26393
    class RandomCronSchedule < RuboCop::Cop::Base
      MSG = <<~MSG
        Avoid randomized cron expressions. This can lead to missed executions.

        See https://gitlab.com/gitlab-com/request-for-help/-/issues/2642
      MSG

      # @!method cron_job_setting?(node)
      def_node_matcher :cron_job_setting?, <<~PATTERN
        (send
          (const nil? :Settings) :cron_jobs)
      PATTERN

      # @!method randomized_cron_string?(node)
      def_node_matcher :randomized_cron_string?, <<~PATTERN
        (dstr
          ...
          (begin
            (send {nil? | (const nil? :Random)} :rand _))
          (str _))
      PATTERN

      def on_send(node)
        @cron_node = cron_job_setting?(node) ? node : nil
      end

      def on_csend(node)
        on_send(node)
      end

      def on_dstr(node)
        return unless @cron_node && randomized_cron_string?(node)

        add_offense(node)
      end
    end
  end
end
