# frozen_string_literal: true

# rubocop:disable Gitlab/BoundedContexts -- Files namespace is legacy
module Files
  class ForkDivergenceChecker
    def initialize(project:, target_project:, start_branch:, original_branch:)
      @project = project
      @target_project = target_project
      @start_branch = start_branch
      @original_branch = original_branch
    end

    def diverged?
      return false unless fork_scenario_exists?
      return false unless fork_ahead_of_upstream?

      true
    end

    def fork_scenario_exists?
      @target_project.present? &&
        @target_project != @project &&
        @start_branch.present?
    end

    def editing_existing_branch?
      # Allow creating new branches even if fork is ahead of upstream
      # to enable submitting changes back via MR
      @original_branch == @start_branch
    end

    def fork_ahead_of_upstream?
      fork_sha = fork_commit&.sha
      upstream_sha = upstream_commit&.sha

      return false unless fork_sha && upstream_sha
      return false if fork_sha == upstream_sha

      @project.repository.ancestor?(upstream_sha, fork_sha)
    end

    def fork_commit
      @fork_commit ||= @project.repository.commit(@start_branch)
    end

    def upstream_commit
      return unless @target_project.present?

      @upstream_commit ||= @target_project.repository.commit(@start_branch)
    end
  end
end
# rubocop:enable Gitlab/BoundedContexts
