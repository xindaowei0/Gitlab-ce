# frozen_string_literal: true

module Packages
  module Npm
    class ProcessPackageFileService
      include Gitlab::Utils::StrongMemoize
      include ExclusiveLeaseGuard

      ExtractionError = Class.new(StandardError)
      PACKAGE_JSON_ENTRY_PATH = 'package/package.json'
      MAX_FILE_SIZE = 4.megabytes
      DEFAULT_LEASE_TIMEOUT = 1.hour.to_i

      def initialize(package_file)
        @package_file = package_file
      end

      def execute
        raise ExtractionError, 'invalid package file' unless valid_package_file?

        with_package_json_entry do |entry|
          raise ExtractionError, 'package.json not found' unless entry
          raise ExtractionError, 'package.json file too large' if entry.size > MAX_FILE_SIZE
        end

        try_obtain_lease { package.default! }

        ServiceResponse.success
      end

      private

      attr_reader :package_file

      def valid_package_file?
        package_file && package&.npm? && !package_file.file.empty_size?
      end

      def package
        package_file.package
      end
      strong_memoize_attr :package

      def with_package_json_entry
        block_called = false

        package_file.file.use_open_file(unlink_early: false) do |open_file|
          Zlib::GzipReader.open(open_file.file_path) do |gz|
            Gem::Package::TarReader.new(gz).seek(PACKAGE_JSON_ENTRY_PATH) do |entry|
              yield(entry)
              block_called = true
            end
          end
        end

        return if block_called

        yield
      end

      # used by ExclusiveLeaseGuard
      def lease_key
        "packages:npm:process_package_file_service:package::#{package.id}"
      end

      # used by ExclusiveLeaseGuard
      def lease_timeout
        DEFAULT_LEASE_TIMEOUT
      end
    end
  end
end
