# frozen_string_literal: true

module BulkImports
  module Common
    module Extractors
      class NdjsonExtractor
        def initialize(relation:)
          @relation = relation
          @tmpdir = Dir.mktmpdir
        end

        def extract(context)
          download_service(context).execute
          decompression_service.execute

          records = ndjson_reader.consume_relation('', relation)

          BulkImports::Pipeline::ExtractedData.new(data: records)
        end

        def remove_tmpdir
          FileUtils.rm_rf(tmpdir)
        end

        private

        attr_reader :relation, :tmpdir

        def filename
          "#{relation}.ndjson.gz"
        end

        def download_service(context)
          # This service looks like it fetches the relation export file from the source and downloads it to the
          # destination. We won't need to fetch an export file from the source anymore, but is there anything to keep
          # in mind when retrieving the export file from object storage?
          # Perhaps there should be two download services, or FileDownloadService should handle source requests and
          # fetching export files from object storage?
          @download_service ||= BulkImports::FileDownloadService.new(
            configuration: context.configuration,
            relative_url: context.entity.relation_download_url_path(relation, context.extra[:batch_number]),
            tmpdir: tmpdir,
            filename: filename
          )
        end

        def decompression_service
          # How should relation export files on object storage be stored? Will they be compressed?
          # I imagine a user downloading the export files from the source would download them as one compressed
          # file and upload that to the destination. On upload, would we unzip it and save to object storage as-is?

          # If this isn't needed, then return if context.configuration.air_gapped?
          @decompression_service ||= BulkImports::FileDecompressionService.new(tmpdir: tmpdir, filename: filename)
        end

        def ndjson_reader
          # Do we need to create a tmpdir for object storage files? NdjsonReader definitely expects it, so if it's not
          # a huge overhead, it seems easy to pass object storage file data to tmpdir and avoid reinventing the wheel
          @ndjson_reader ||= Gitlab::ImportExport::Json::NdjsonReader.new(tmpdir)
        end
      end
    end
  end
end
