# frozen_string_literal: true

module MergeRequests
  class MergeRequestDiffComparison
    attr_reader :merge_request_diff, :project

    def initialize(merge_request_diff)
      @merge_request_diff = merge_request_diff
      @project = merge_request_diff.project
    end

    def compare_with(sha)
      CompareService
        .new(project, merge_request_diff.head_commit_sha)
        .execute(project, sha, straight: true)
    end
  end
end
