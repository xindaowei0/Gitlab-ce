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

        def offline_file_key(context)
          filename = if context.extra[:batch_number]
                       "#{relation}/batch_#{context.extra[:batch_number]}.ndjson.gz"
                     else
                       "#{relation}.ndjson.gz"
                     end

          context.full_file_key(filename)
        end

        def download_service(context)
          if context.offline?
            @download_service ||= BulkImports::OfflineFileDownloadService.new(
              configuration: context.configuration,
              file_key: offline_file_key(context),
              tmpdir: tmpdir,
              filename: filename
            )
          else
            @download_service ||= BulkImports::FileDownloadService.new(
              configuration: context.configuration,
              relative_url: context.entity.relation_download_url_path(relation, context.extra[:batch_number]),
              tmpdir: tmpdir,
              filename: filename
            )
          end
        end

        def decompression_service
          @decompression_service ||= BulkImports::FileDecompressionService.new(tmpdir: tmpdir, filename: filename)
        end

        def ndjson_reader
          @ndjson_reader ||= Gitlab::ImportExport::Json::NdjsonReader.new(tmpdir)
        end
      end
    end
  end
end
