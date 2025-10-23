# frozen_string_literal: true

module Gitlab
  module LocalAndRemoteStorageMigration
    class ArtifactMigrater < Gitlab::LocalAndRemoteStorageMigration::BaseMigrater
      private

      def migrate(items, store)
        items.each_batch(of: batch_size) do |batch|
          batch.each do |item|
            item.file.migrate!(store)

            FilePathFixer.fix_file_path!(item) if store == ObjectStorage::Store::LOCAL

            log_success(item, store)
          rescue NoMethodError, ArgumentError, Errno::ENOENT, Errno::EACCES, Errno::ENOTDIR, Errno::EEXIST, IOError => e
            log_error(e, item)
          end
        end
      end

      def items_with_files_stored_locally
        ::Ci::JobArtifact.with_files_stored_locally
      end

      def items_with_files_stored_remotely
        ::Ci::JobArtifact.with_files_stored_remotely
      end
    end
  end
end
