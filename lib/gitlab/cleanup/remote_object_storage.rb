# frozen_string_literal: true

module Gitlab
  module Cleanup
    class RemoteObjectStorage
      attr_reader :logger, :config, :model_class

      BATCH_SIZE = 100

      def initialize(storage_type, model_class, logger: nil)
        @storage_type = storage_type
        @model_class = model_class
        @logger = logger || Gitlab::AppLogger
        @config = ObjectStorage::Config::LOCATIONS.fetch(storage_type).object_store
      end

      def run!(dry_run: true, delete: false, batch_size: BATCH_SIZE)
        unless config.enabled
          logger.warn Rainbow("Object storage not enabled for #{@storage_type}. Skipping.").yellow
          return
        end

        if bucket_prefix.present?
          error_message = "#{@storage_type} is configured with a bucket prefix '#{bucket_prefix}'.\n"
          error_message += "Unfortunately, prefixes are not supported for this Rake task.\n"
          # At the moment, Fog does not provide a cloud-agnostic way of iterating through a bucket with a prefix.
          logger.error Rainbow(error_message).red
          return
        end

        action = delete ? 'delete' : 'move to lost and found'
        dry_run_suffix = dry_run ? '. Dry run' : ''
        logger.info "Looking for orphaned remote #{@storage_type} files to #{action}#{dry_run_suffix}..."

        each_orphan_file(batch_size) do |file|
          info = if dry_run
                   "Can be #{delete ? 'deleted' : 'moved to lost and found'}: #{file.key}"
                 elsif delete
                   file.destroy
                   "Deleted: #{file.key}"
                 else
                   new_path = move_to_lost_and_found(file)
                   "Moved to lost and found: #{file.key} -> #{new_path}"
                 end

          logger.info(info)
        end
      end

      private

      # Default implementation, override in specific cleaner classes if needed
      def each_orphan_file(batch_size = BATCH_SIZE)
        # we want to skip files already moved to lost_and_found directory
        lost_dir_match = "^#{lost_and_found_dir}\/"

        remote_directory.files.each_slice(batch_size) do |remote_files|
          remote_files.reject! { |file| file.key.match(/#{lost_dir_match}/) }
          file_paths = remote_files.map(&:key)
          tracked_paths = find_tracked_paths(file_paths)

          remote_files.reject! { |file| tracked_paths.include?(file.key) }
          remote_files.each do |file|
            yield file
          end
        end
      end

      # Override this method in specific cleaner classes
      def find_tracked_paths(file_paths) # rubocop:disable Lint/UnusedMethodArgument -- should be overridden
        # This is a placeholder implementation that should be overridden in specific cleaner classes
        []
      end

      def move_to_lost_and_found(file)
        new_path = "#{lost_and_found_dir}/#{file.key}"

        file.copy(config['remote_directory'], new_path)
        file.destroy

        new_path
      end

      def lost_and_found_dir
        'lost_and_found'
      end

      def remote_directory
        connection.directories.new(key: config['remote_directory'])
      end

      def connection
        ::Fog::Storage.new(config['connection'].symbolize_keys)
      end

      def bucket_prefix
        config.bucket_prefix
      end
    end
  end
end
