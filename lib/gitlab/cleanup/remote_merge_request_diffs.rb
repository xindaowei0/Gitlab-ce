# frozen_string_literal: true

module Gitlab
  module Cleanup
    class RemoteMergeRequestDiffs < RemoteObjectStorage
      def initialize(logger: nil)
        super(:external_diffs, ::MergeRequestDiff, logger: logger)
      end

      private

      # rubocop: disable CodeReuse/ActiveRecord -- this is not a reusable scope
      def find_tracked_paths(file_paths)
        model_class
          .where(external_diff_store: ObjectStorage::Store::REMOTE, external_diff: file_paths)
          .pluck(:external_diff)
      end
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
