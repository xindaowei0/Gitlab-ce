# frozen_string_literal: true

module Gitlab
  module Cleanup
    class RemotePackageFiles < RemoteObjectStorage
      def initialize(logger: nil)
        super(:packages, ::Packages::PackageFile, logger: logger)
      end

      private

      # rubocop: disable CodeReuse/ActiveRecord -- this is not a reusable scope
      def find_tracked_paths(file_paths)
        model_class.where(file_store: ObjectStorage::Store::REMOTE, file: file_paths).pluck(:file)
      end
      # rubocop: enable CodeReuse/ActiveRecord
    end
  end
end
