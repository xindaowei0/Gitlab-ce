# frozen_string_literal: true

module Packages
  module TerraformModule
    class ProcessPackageFileService
      include Gitlab::Utils::StrongMemoize

      ExtractionError = Class.new(StandardError)

      def initialize(package_file)
        @package_file = package_file
      end

      def execute
        raise ExtractionError, 'invalid package file' unless valid_package_file?

        result = nil

        with_zip_file do |zip_file|
          result = ::Packages::TerraformModule::Metadata::ExtractFilesService.new(zip_file).execute
        end

        ServiceResponse.success(payload: result&.payload)
      end

      private

      attr_reader :package_file

      def valid_package_file?
        package_file && package_file.package&.terraform_module? && !package_file.file.empty_size?
      end

      def with_zip_file(&block)
        package_file.file.use_open_file(unlink_early: false) do |open_file|
          Zlib::GzipReader.open(open_file.file_path) do |gzip_file|
            Gem::Package::TarReader.new(gzip_file, &block)
          end
        rescue Zlib::GzipFile::Error => e
          case e.message
          when 'not in gzip format'
            Zip::File.open(open_file.file_path, &block) # rubocop:disable Performance/Rubyzip -- Zip::InputStream has some limitations https://github.com/rubyzip/rubyzip/issues/510
          else
            raise ExtractionError, e.message
          end
        end
      end
    end
  end
end
