# frozen_string_literal: true

require "fog/google"

module QA
  module Tools
    module Ci
      class ExportCodePathsMapping
        include Helpers

        PROJECT = "gitlab-qa-resources"
        BUCKET = "code-path-mappings"

        def self.export(mapping_files_glob)
          new(mapping_files_glob).export
        end

        def initialize(mapping_files_glob)
          @mapping_files_glob = mapping_files_glob
        end

        # Export code path mappings to GCP
        #
        # @return [void]
        def export
          return logger.warn("No files matched pattern '#{mapping_files}'") if mapping_files.empty?

          logger.info("Number of mapping files found: #{mapping_files.size}")

          file = "test-code-paths-mapping-merged-#{SecureRandom.hex(6)}.json"
          File.write(file, mapping_data.to_json) && logger.debug("Saved test code paths mapping to #{file}")
          client.put_object(BUCKET, file, JSON.pretty_generate(mapping_data))
        rescue StandardError => e
          logger.error("Failed to upload code paths mapping to GCS. Error: #{e}")
        end

        private

        attr_reader :mapping_files_glob

        # Mapping data files
        #
        # @return [Array]
        def mapping_files
          @mapping_files ||= Dir.glob(mapping_files_glob)
        end

        # Code paths mapping data
        #
        # @return [Hash]
        def mapping_data
          array_of_hashes = mapping_files
            .flat_map { |file| JSON.parse(File.read(file)) }
          @mapping_data ||= array_of_hashes.reduce(:merge!)
        end

        # GCS client
        #
        # @return [Fog::Storage::GoogleJSON]
        def client
          @client ||= Fog::Storage::Google.new(google_project: PROJECT, **gcs_credentials)
        end

        # GCS credentials json
        #
        # @return [Hash]
        def gcs_credentials
          json_key = ENV["QA_CODE_PATH_MAPPINGS_GCS_CREDENTIALS"] || raise(
            "QA_CODE_PATH_MAPPINGS_GCS_CREDENTIALS env variable is required!"
          )
          return { google_json_key_location: json_key } if File.exist?(json_key)

          { google_json_key_string: json_key }
        end
      end
    end
  end
end
