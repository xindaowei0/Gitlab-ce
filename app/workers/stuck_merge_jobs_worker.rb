# frozen_string_literal: true

class StuckMergeJobsWorker # rubocop:disable Scalability/IdempotentWorker
  include ApplicationWorker

  data_consistency :always

  include CronjobQueue # rubocop:disable Scalability/CronWorkerContext

  feature_category :code_review_workflow

  def self.logger
    Gitlab::AppLogger
  end

  # rubocop: disable CodeReuse/ActiveRecord
  def perform
    stuck_merge_requests_with_merge_jid.find_in_batches(batch_size: 100) do |group|
      jids = group.map(&:merge_jid)

      # Find the jobs that aren't currently running or that exceeded the threshold.
      completed_jids = Gitlab::SidekiqStatus.completed_jids(jids)

      if completed_jids.any?
        completed_ids = group.select { |merge_request| completed_jids.include?(merge_request.merge_jid) }.map(&:id)

        apply_current_state!(completed_jids, completed_ids)
      end
    end

    return unless Feature.enabled?(:unstick_locked_mrs_without_merge_jid) # rubocop:disable Gitlab/FeatureFlagWithoutActor -- This worker is not scoped to a specific project

    stuck_merge_requests_without_merge_jid.find_in_batches(batch_size: 100) do |group|
      merge_requests_to_reopen = []
      merge_request_ids_to_mark_as_merged = []

      group.each do |merge_request|
        next unless should_unstick?(merge_request)

        # Set MR to be marked as merged if one of the following is true:
        # - it already has merged_commit_sha in the DB
        # - it alreeady has merge_commit_sha in the DB
        # - it has no diffs where source and target branches are compared
        #
        # This means the MR changes were already merged.
        #
        # We read the value of the column from the DB instead of MergeRequest#merged_commit_sha
        # as that method can return nil when MR is still not merged.
        #
        # We also check the `merge_commit_sha` if present as there are older MRs that do not have
        # `merged_commit_sha` set on merge.
        #
        # When both attributes aren't set, we check if the MR still has diffs to see
        # if the MR changes are already merged or not.
        if merge_request.read_attribute(:merged_commit_sha).present? ||
            merge_request.merge_commit_sha.present? ||
            (merge_request.source_and_target_branches_exist? && !merge_request.has_diffs?)
          merge_request_ids_to_mark_as_merged << merge_request.id
        else
          # Set MR to be unlocked since it's stuck and maybe not merged yet.
          merge_requests_to_reopen << merge_request
        end
      end

      mark_merge_requests_as_merged(MergeRequest.where(id: merge_request_ids_to_mark_as_merged))
      unlock_merge_requests(merge_requests_to_reopen)

      updated_mr_ids = merge_request_ids_to_mark_as_merged | merge_requests_to_reopen.map(&:id)
      self.class.logger.info("Updated state of locked MRs without JIDs. IDs: #{updated_mr_ids.join(', ')}")
    end
  end
  # rubocop: enable CodeReuse/ActiveRecord

  private

  # rubocop: disable CodeReuse/ActiveRecord
  def apply_current_state!(completed_jids, completed_ids)
    merge_requests = MergeRequest.where(id: completed_ids)

    mark_merge_requests_as_merged(merge_requests.where.not(merge_commit_sha: nil))
    unlock_merge_requests(merge_requests.where(merge_commit_sha: nil))

    self.class.logger.info("Updated state of locked merge jobs. JIDs: #{completed_jids.join(', ')}")
  end
  # rubocop: enable CodeReuse/ActiveRecord

  # rubocop: disable CodeReuse/ActiveRecord
  def stuck_merge_requests_with_merge_jid
    MergeRequest.select('id, merge_jid').with_state(:locked).where.not(merge_jid: nil).reorder(nil)
  end
  # rubocop: enable CodeReuse/ActiveRecord

  # rubocop: disable CodeReuse/ActiveRecord
  def stuck_merge_requests_without_merge_jid
    MergeRequest.with_state(:locked).where(merge_jid: nil).reorder(nil)
  end
  # rubocop: enable CodeReuse/ActiveRecord

  # Check if MR is still in the process of merging so we don't interrupt the process.
  # MergeRequest::MergeService will acquire a lease when merging and keep it for
  # 15 minutes so we can check if the lease still exists and we can consider
  # the MR as still merging.
  def should_unstick?(merge_request)
    !merge_request.merge_exclusive_lease.exists?
  end

  def mark_merge_requests_as_merged(merge_requests)
    merge_requests.update_all(state_id: MergeRequest.available_states[:merged])
  end

  # Do not reopen merge requests using direct queries.
  # We rely on state machine callbacks to update head_pipeline_id
  def unlock_merge_requests(merge_requests)
    errors = Hash.new { |h, k| h[k] = [] }

    merge_requests.each do |mr|
      mjid = mr.merge_jid

      next if mr.unlock_mr

      mr.errors.full_messages.each do |msg|
        errors[msg] << if mjid.present?
                         ["#{mjid}|#{mr.id}"]
                       else
                         [mr.id]
                       end
      end
    end

    built_errors = errors.map { |k, v| "#{k} - IDS: #{v.join(',')}\n" }.join
    self.class.logger.info("Errors:\n#{built_errors}")
  end
end

StuckMergeJobsWorker.prepend_mod
