# frozen_string_literal: true

module MergeRequests
  module Mergeability
    class CheckLfsFileLocksService < CheckBaseService
      identifier :locked_lfs_files
      description 'Checks whether the merge request contains locked LFS files'

      CACHE_KEY = 'merge_request:%{mrid}:lfs_file_lock_mergeability:%{epoch}'

      def execute
        if contains_locked_lfs_files?
          failure
        else
          success
        end
      end

      def skip?
        false
      end

      def cacheable?
        true
      end

      def cache_key
        format(CACHE_KEY, mrid: merge_request.id, epoch: project.lfs_file_locks_changed_epoch)
      end

      private

      delegate :project, to: :merge_request
      delegate :repository, to: :project

      def contains_locked_lfs_files?
        return false unless project.lfs_enabled? && project.any_lfs_file_locks?

        changed_paths = repository.find_changed_paths(
          merge_request.commits, merge_commit_diff_mode: :all_parents
        ).map(&:path)

        project.lfs_file_locks.for_paths(changed_paths).by_other_users(merge_request.author_id).exists?
      end
    end
  end
end
