# frozen_string_literal: true

module MergeRequests
  module Refresh
    class NotificationService < MergeRequests::Refresh::BaseService
      attr_reader :push

      def execute(oldrev, newrev, ref)
        @push = Gitlab::Git::Push.new(@project, oldrev, newrev, ref)

        find_new_commits
        notify
      end

      private

      def notify
        merge_requests_for_source_branch.each do |mr|
          outdate_suggestions(mr)
          mark_pending_todos_done(mr)

          # Leave a system note if a branch was deleted/added
          comment_mr_branch_presence_changed(mr) if branch_added_or_removed?

          # Add comment about pushing new commits to merge requests and send notification emails
          notify_about_push(mr)

          merge_request_activity_counter.track_mr_including_ci_config(user: mr.author, merge_request: mr)
        end
      end

      def outdate_suggestions(merge_request)
        outdate_service.execute(merge_request)
      end

      def outdate_service
        @outdate_service ||= Suggestions::OutdateService.new
      end

      def mark_pending_todos_done(merge_request)
        todo_service.merge_request_push(merge_request, @current_user)
      end

      def branch_added_or_removed?
        @push.branch_added? || @push.branch_removed?
      end
      strong_memoize_attr :branch_added_or_removed?

      # Add comment about branches being deleted or added to merge requests
      def comment_mr_branch_presence_changed(merge_request)
        presence = @push.branch_added? ? :add : :delete

        SystemNoteService.change_branch_presence(
          merge_request, merge_request.project, @current_user,
          :source, @push.branch_name, presence)
      end

      # Add comment about pushing new commits to merge requests and send notification emails
      def notify_about_push(merge_request)
        return unless @commits.present?

        mr_commit_ids = Set.new(merge_request.commit_shas)

        new_commits, existing_commits = @commits.partition do |commit|
          mr_commit_ids.include?(commit.id)
        end

        SystemNoteService.add_commits(
          merge_request, merge_request.project,
          @current_user, new_commits,
          existing_commits, @push.oldrev
        )

        notification_service.push_to_merge_request(merge_request, @current_user, new_commits: new_commits,
          existing_commits: existing_commits)
      end

      def find_new_commits
        if @push.branch_added?
          @commits = []

          merge_request = merge_requests_for_source_branch.first
          return unless merge_request

          begin
            # Since any number of commits could have been made to the restored branch,
            # find the common root to see what has been added.
            common_ref = @project.repository.merge_base(merge_request.diff_head_sha, @push.newrev)
            # If the a commit no longer exists in this repo, gitlab_git throws
            # a Rugged::OdbError. This is fixed in https://gitlab.com/gitlab-org/gitlab_git/merge_requests/52
            @commits = @project.repository.commits_between(common_ref, @push.newrev) if common_ref
          rescue StandardError
          end
        elsif @push.branch_removed?
          # No commits for a deleted branch.
          @commits = []
        else
          @commits = @project.repository.commits_between(@push.oldrev, @push.newrev)
        end
      end
    end
  end
end

MergeRequests::Refresh::NotificationService.prepend_mod_with('MergeRequests::Refresh::NotificationService')
