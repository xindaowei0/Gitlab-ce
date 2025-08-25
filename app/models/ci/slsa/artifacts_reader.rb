# frozen_string_literal: true

module Ci
  module Slsa
    class ArtifactsReader
      MAX_FILES_IN_BUNDLE = 1000

      Error = Class.new(StandardError)
      BundleTooLarge = Class.new(Error)
      ArtifactTooLarge = Class.new(Error)
      DiskFull = Class.new(Error)
      TooManyFiles = Class.new(Error)

      def initialize(
        job,
        max_archive_size:)
        @job = job
        @max_archive_size = max_archive_size
        @metadata = job.artifacts_metadata_entry('', recursive: true)

        validate_bundle!
      end

      def files
        artifacts = artifacts_in_metadata
        @job.artifacts_file.use_open_file(unlink_early: false) do |tmp_open_file|
          zip_file_path = tmp_open_file.file_path

          Zip::File.open(zip_file_path) do |zip_file| # rubocop:disable Performance/Rubyzip -- General purpose flag Bit 3 is set so not possible to get proper info from local header
            artifacts.each do |artifact|
              entry = zip_file.get_entry(artifact)

              yield entry.name, entry.get_input_stream
            end
          end
        end
      rescue Errno::EDQUOT, Errno::ENOSPC
        raise DiskFull, "#{job_id} Unable to download artifact bundle: insufficient disk space"
      end

      private

      def artifacts_in_metadata
        files = []
        @metadata.entries.each do |path, metadata|
          next if path.end_with?("/")

          validate_artifact!(path, metadata)
          files << path
        end

        files
      end

      def validate_bundle!
        if @job.artifacts_size > @max_archive_size
          raise BundleTooLarge,
            "Artifacts archive for job `#{@job.name}` is too large: " \
              "#{bytes_to_human_size(@job.job_artifacts_archive.size)} " \
              "exceeds maximum of #{bytes_to_human_size(@max_archive_size)}"
        end

        raise Error, "Job doesn't exist" unless @job
        raise Error, "#{job_id} does not have artifacts" unless @job.artifacts?
        raise Error, "#{job_id} has missing artifacts metadata and cannot be extracted" unless @job.artifacts_metadata?
        raise Error, "#{job_id} has invalid metadata" unless @metadata

        nb_files = @metadata.entries.length
        raise TooManyFiles, "#{job_id} too many files in bundle (#{nb_files})" if nb_files > MAX_FILES_IN_BUNDLE
      end

      def validate_artifact!(path, metadata_entry)
        raise Error, "#{path} has invalid metadata" unless metadata_entry

        file_size = metadata_entry[:size]
        return unless file_size > @max_archive_size

        raise ArtifactTooLarge,
          "The file `#{path}` in job `#{@job.name}` is too large: " \
            "#{bytes_to_human_size(file_size)} " \
            "exceeds maximum of #{bytes_to_human_size(@max_archive_size)}"
      end

      def job_id
        "Job `#{@job.name}` (#{@job.id})"
      end

      def bytes_to_human_size(size)
        ActiveSupport::NumberHelper.number_to_human_size(size)
      end
    end
  end
end
