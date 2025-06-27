# frozen_string_literal: true

require 'digest'

module Ci
  module Slsa
    class UploadStatementService < ::BaseService
      def initialize(build)
        @build = build
      end

      def execute
        return error("build not provided") unless @build

        provenance_json = Ci::Slsa::ProvenanceStatement.from_build(@build).to_json
        uploaded_file = get_uploaded_file(provenance_json)

        return error("unable to upload file") unless uploaded_file

        parameters = {
          artifact_type: "slsa_provenance_statement",
          artifact_format: "raw",
          accessibility: "private"
        }

        ::Ci::JobArtifacts::CreateService.new(@build).execute(uploaded_file, parameters)
      end

      private

      def get_uploaded_file(provenance_json)
        uploaded_file = nil
        Tempfile.open do |file|
          path = file.path
          file.write(provenance_json)
          file.flush

          sha256 = Digest::SHA256.file(path).hexdigest

          uploaded_file = UploadedFile.new(path, filename: "slsa_provenance_statement.json", sha256: sha256)
        end

        uploaded_file
      end
    end
  end
end

Ci::Slsa::UploadStatementService.prepend_mod
