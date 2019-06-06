# frozen_string_literal: true

module MergeRequests
  class MergeabilityCheckService < ::BaseService
    include Gitlab::Utils::StrongMemoize

    delegate :project, :merge_ref_head, to: :@merge_request
    delegate :repository, to: :project

    def initialize(merge_request)
      @merge_request = merge_request
    end

    # Updates the MR merge_status. Whenever it switches to a can_be_merged state,
    # the merge-ref is refreshed.
    #
    # Returns a ServiceResponse indicating merge_status is/became can_be_merged
    # and the merge-ref is synced. Success in case of being/becoming mergeable,
    # error otherwise.
    def execute
      return ServiceResponse.error(message: 'Invalid argument') unless merge_request
      return ServiceResponse.error(message: 'Unsupported operation') if Gitlab::Database.read_only?

      update_merge_status

      unless merge_request.can_be_merged?
        return ServiceResponse.error(message: 'Merge request is not mergeable')
      end

      unless payload.fetch(:merge_ref_head)
        return ServiceResponse.error(message: 'Merge ref was not found')
      end

      ServiceResponse.success(payload: payload)
    end

    private

    attr_reader :merge_request

    def payload
      strong_memoize(:payload) do
        {
          merge_ref_head: merge_ref_head_payload
        }
      end
    end

    def merge_ref_head_payload
      commit = merge_ref_head

      return unless commit

      target_id, source_id = commit.parent_ids

      {
        commit_id: commit.id,
        source_id: source_id,
        target_id: target_id
      }
    end

    def update_merge_status
      ensure_unchecked_merge_status

      return unless merge_request.recheck_merge_status?

      if can_git_merge?
        merge_to_ref && merge_request.mark_as_mergeable
      else
        merge_request.mark_as_unmergeable
      end
    end

    # Updates MergeRequest#merge_status to "unchecked" if the merge-ref got out of
    # sync with the target-branch state.
    #
    # Given MergeRequests::RefreshService is called async, it might happen that the target
    # branch gets updated, but the MergeRequest#merge_status lags behind.
    def ensure_unchecked_merge_status
      merge_request.mark_as_unchecked if merge_request.can_be_merged? && outdated_merge_ref?
    end

    # Checks if the existing merge-ref is synced with the target branch.
    #
    # Returns false if the merge-ref does not exists or is out of sync.
    def outdated_merge_ref?
      ref_head = merge_ref_head

      return true unless ref_head
      return true unless target_id = merge_request.target_branch_sha

      ref_head.parent_ids.exclude?(target_id)
    end

    def can_git_merge?
      !merge_request.broken? && repository.can_be_merged?(merge_request.diff_head_sha, merge_request.target_branch)
    end

    def merge_to_ref
      result = MergeRequests::MergeToRefService.new(project, merge_request.author).execute(merge_request)
      result[:status] == :success
    end
  end
end
