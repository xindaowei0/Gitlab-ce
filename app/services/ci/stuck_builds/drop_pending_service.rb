# frozen_string_literal: true

module Ci
  module StuckBuilds
    class DropPendingService
      include DropHelpers

      BUILD_PENDING_OUTDATED_TIMEOUT = 1.day

      # Expand job stuck timeout from 1 hour to 1 day to accomdoate DL team
      BUILD_PENDING_STUCK_TIMEOUT = 1.day
      # Allow jobs with 'allow-to-queue' tag to stay pending for 7 days
      # as long as there's a runner available (ie not stuck)
      BUILD_PENDING_OUTDATED_TIMEOUT_LONG = 7.days
      BUILD_PENDING_LONG_TAG = 'allow-to-queue'

      def execute
        Gitlab::AppLogger.info "#{self.class}: Cleaning pending timed-out builds"

        # Drop builds with/without matching tag at different timeout
        drop(
          pending_builds_with_tag(BUILD_PENDING_OUTDATED_TIMEOUT_LONG.ago, BUILD_PENDING_LONG_TAG),
          failure_reason: :stuck_or_timeout_failure
        )

        drop(
          pending_builds_without_tag(BUILD_PENDING_OUTDATED_TIMEOUT.ago, BUILD_PENDING_LONG_TAG),
          failure_reason: :stuck_or_timeout_failure
        )

        drop_stuck(
          pending_builds(BUILD_PENDING_STUCK_TIMEOUT.ago),
          failure_reason: :stuck_or_timeout_failure
        )
      end

      private

      # rubocop: disable CodeReuse/ActiveRecord
      # We're adding the ordering clause by `created_at` and `project_id`
      # because we want to force the query planner to use the
      # `ci_builds_gitlab_monitor_metrics` index all the time.
      def pending_builds(timeout)
        Ci::Build
          .pending
          .created_at_before(timeout)
          .updated_at_before(timeout)
          .order(created_at: :asc, project_id: :asc)
      end

      # Find builds with matching tag
      def pending_builds_with_tag(timeout, tag)
        pending_builds(timeout)
          .joins(:taggings, :tags).where(tags: { name: tag })
      end

      # Find builds without matching tag
      def pending_builds_without_tag(timeout, tag)
        pending_builds(timeout).where.not(id: pending_builds_with_tag(timeout, tag).pluck(:id)) # rubocop: disable Database/AvoidUsingPluckWithoutLimit
      end
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
