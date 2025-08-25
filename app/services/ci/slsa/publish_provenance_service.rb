# frozen_string_literal: true

require 'digest'

module Ci
  module Slsa
    class PublishProvenanceService < ::BaseService
      HASH_READ_CHUNK_SIZE = 4096

      def initialize(build)
        @build = build
      end

      def execute
        return ServiceResponse.error(message: "Unable to find build") unless @build

        max_archive_size = Gitlab::CurrentSettings.current_application_settings.max_artifacts_content_include_size
        reader = ArtifactsReader.new(@build, max_archive_size: max_archive_size)

        reader.files do |artifact_path, file_input_stream|
          hash = hash(file_input_stream)
          Gitlab::AppJsonLogger.info(class: self.class.name, message: "Performing attestation for artifact",
            hash: hash, path: artifact_path)

          # TODO: sign statement using `cosign`.
        end

        ServiceResponse.success(message: "OK")
      end

      def hash(file_input_stream)
        sha = Digest::SHA256.new

        loop do
          chunk = file_input_stream.read(HASH_READ_CHUNK_SIZE)

          break unless chunk

          sha << chunk
        end

        sha.hexdigest
      end
    end
  end
end

Ci::Slsa::PublishProvenanceService.prepend_mod
