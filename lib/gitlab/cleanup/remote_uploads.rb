# frozen_string_literal: true

module Gitlab
  module Cleanup
    class RemoteUploads < RemoteObjectStorage
      def initialize(logger: nil)
        super(:uploads, ::Upload, logger: logger)
      end

      private

      # rubocop: disable CodeReuse/ActiveRecord -- this is not a reusable scope
      def find_tracked_paths(file_paths)
        model_class.where(store: ObjectStorage::Store::REMOTE, path: file_paths).pluck(:path)
      end
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
