# frozen_string_literal: true

module Packages
  module TerraformModule
    module Metadata
      class ExtractFilesService
        MAX_FILE_SIZE = 3.megabytes
        README_FILES = %w[README.md README].freeze

        ExtractionError = Class.new(StandardError)

        def initialize(archive_file)
          @archive_file = archive_file
          @metadata = {}
        end

        def execute
          parse_file
          process_metadata

          ServiceResponse.success(payload: metadata)
        end

        private

        attr_reader :archive_file, :metadata

        def parse_file
          Tempfile.create('extracted_terraform_module_metadata') do |tmp_file|
            process_archive do |entry|
              case entry
              when Gem::Package::TarReader::Entry
                process_tar_entry(tmp_file, entry)
              when Zip::Entry
                process_zip_entry(tmp_file, entry)
              end
            end
          end
        end

        def process_archive
          archive_file.each do |entry|
            next unless entry.file? && entry.size <= MAX_FILE_SIZE

            yield(entry)
          end
        end

        def process_tar_entry(tmp_file, entry)
          return unless metadata_file?(entry.full_name)

          File.open(tmp_file.path, 'w+') do |file|
            IO.copy_stream(entry, file)
            file.rewind
            raise ExtractionError, 'metadata file has the wrong entry size' if File.size(file) > MAX_FILE_SIZE

            parse_and_merge_metadata(file, entry.full_name)
          end
        end

        def process_zip_entry(tmp_file, entry)
          return unless metadata_file?(entry.name)

          entry.extract(tmp_file.path) { true }
          File.open(tmp_file.path) do |file|
            parse_and_merge_metadata(file, entry.name)
          end
        rescue Zip::EntrySizeError => e
          raise ExtractionError, "metadata file has the wrong entry size: #{e.message}"
        end

        def metadata_file?(entry_name)
          File.extname(entry_name) == '.tf' || File.basename(entry_name).in?(README_FILES)
        end

        def parse_and_merge_metadata(file, entry_name)
          parsed_content = ::Packages::TerraformModule::Metadata::ParseFileService
                             .new(file, entry_name)
                             .execute
                             .payload

          deep_merge_metadata(parsed_content)
        end

        def deep_merge_metadata(parsed_content)
          return if parsed_content.empty?

          metadata.deep_merge!(parsed_content) do |_, old, new|
            if [old, new].all?(Array)
              old + new
            else
              new
            end
          end
        end

        def process_metadata
          metadata[:submodules]&.each_value do |v|
            metadata[:root][:resources] |= v[:resources]
            metadata[:root][:dependencies][:modules] |= v.dig(:dependencies, :modules)
            metadata[:root][:dependencies][:providers] |= v.dig(:dependencies, :providers)
          end
          metadata[:examples]&.each_value do |v|
            metadata[:root][:resources] |= v[:resources]
            metadata[:root][:dependencies][:modules] |= v.dig(:dependencies, :modules)
            metadata[:root][:dependencies][:providers] |= v.dig(:dependencies, :providers)
            v.delete(:resources)
            v.delete(:dependencies)
          end
        end
      end
    end
  end
end
