module MergeRequests
  class UpdateMergeRefService
    def initialize(merge_request)
      @merge_request = merge_request
    end

    def execute
      return unless @merge_request.class.state_machines[:merge_status].check_state?(merge_status) &&
                    Gitlab::Database.read_write?

      can_be_merged =
        !@merge_request.broken? && @merge_request.project.repository.can_be_merged?(diff_head_sha, target_branch)

      if can_be_merged
        mark_as_mergeable
      else
        mark_as_unmergeable
      end
    end

    private

    def mark_as_mergeable
      @merge_request.mark_as_mergeable
      MergeRequests::MergeToRefService.new(@merge_request).execute
    end

    def mark_as_unmergeable
      @merge_request.mark_as_unmergeable
    end
  end
end
