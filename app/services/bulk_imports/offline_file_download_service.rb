# frozen_string_literal: true

# File Download Service allows remote file download into tmp directory.
# TODO: This is the least DRY code of my career, this can be DRYED up later
#
# @param configuration [BulkImports::Configuration] Config object containing object storage configuration
# @param file_key [String] Full file key of object on object storage instance, not including bucket.
# @param tmpdir [String] Temp directory to store downloaded file to. Must be located under `Dir.tmpdir`.
# @param file_size_limit [Integer] Maximum allowed file size. If 0, no limit will apply.
# @param allowed_content_types [Array<String>] Allowed file content types
# @param filename [String] Name of downloaded file. Must not be nil, does not need to match file_kay.
module BulkImports
  class OfflineFileDownloadService
    include ::BulkImports::FileDownloads::FilenameFetch
    include ::BulkImports::FileDownloads::Validations

    ServiceError = Class.new(StandardError)

    DEFAULT_ALLOWED_CONTENT_TYPES = %w[application/gzip application/octet-stream].freeze
    LAST_CHUNK_CONTEXT_CHAR_LIMIT = 200

    def initialize(
      configuration:,
      file_key:,
      filename:,
      tmpdir:,
      file_size_limit: default_file_size_limit,
      allowed_content_types: DEFAULT_ALLOWED_CONTENT_TYPES)
      @configuration = configuration
      @file_key = file_key
      @filename = filename
      @tmpdir = tmpdir
      @file_size_limit = file_size_limit
      @allowed_content_types = allowed_content_types
      @remote_content_validated = false
    end

    def execute
      validate_tmpdir
      validate_filepath
      validate_url

      download_file

      validate_symlink

      filepath
    end

    private

    attr_reader :configuration, :file_key, :tmpdir, :file_size_limit, :allowed_content_types,
      :response_headers, :response_code, :filename

    def download_file
      logger.info(
        message: "Using offline download service to fetch #{file_key} from object storage"
      )

      File.open(filepath, 'wb') do |file|
        bytes_downloaded = 0

        objbect_storage_client.stream(file_key) do |chunk|
          next if bytes_downloaded == 0 && [301, 302, 303, 307, 308].include?(chunk.code)

          if BulkImports::NetworkError::RETRIABLE_HTTP_CODES.include?(chunk.code)
            # TODO: Make sure error messages are sanitized before they can be logged, URLs are signed
            raise BulkImports::NetworkError.new(
              "Error downloading file from #{file_key}. Error code: #{chunk.code}",
              response: chunk.http_response
            )
          end

          @response_code = chunk.code
          @response_headers ||= Gitlab::HTTP::Response::Headers.new(chunk.http_response.to_hash)
          @last_chunk_context = chunk

          unless @remote_content_validated
            validate_content_type

            @remote_content_validated = true
          end

          bytes_downloaded += chunk.size

          validate_size!(bytes_downloaded)

          raise(ServiceError, "File download error #{chunk.code}") unless chunk.code == 200

          file.write(chunk)
        end
      end
    rescue StandardError => e
      FileUtils.rm_f(filepath)

      raise e
    end

    def raise_error(message)
      logger.warn(
        message: message,
        response_code: response_code,
        response_headers: response_headers,
        last_chunk_context: last_chunk_context
      )

      raise ServiceError, message
    end

    def objbect_storage_client
      @objbect_storage_client ||= BulkImports::Clients::ObjectStorage.new(
        bucket: configuration.bucket,
        credentials: configuration.object_storage_credentials
      )
    end

    def allow_local_requests?
      ::Gitlab::CurrentSettings.allow_local_requests_from_web_hooks_and_services?
    end

    def validate_tmpdir
      Gitlab::PathTraversal.check_allowed_absolute_path!(tmpdir, [Dir.tmpdir])
    end

    def filepath
      @filepath ||= File.join(@tmpdir, filename)
    end

    def logger
      @logger ||= Logger.build
    end

    def validate_url
      ::Gitlab::HTTP_V2::UrlBlocker.validate!(
        objbect_storage_client.resource_url(file_key),
        allow_localhost: allow_local_requests?,
        allow_local_network: allow_local_requests?,
        schemes: %w[http https],
        deny_all_requests_except_allowed: ::Gitlab::CurrentSettings.deny_all_requests_except_allowed?,
        outbound_local_requests_allowlist: ::Gitlab::CurrentSettings.outbound_local_requests_whitelist) # rubocop:disable Naming/InclusiveLanguage -- existing setting
    end

    # Thought: If we're treating object storage like an external server by generating a pre-signed URL for it,
    # we'll still need to validate file sizes since it's effectively identical to making an HTTP request to another
    # instance. That means we'll probably still need to compress relation files on export and decompress on the source.
    # Question: Is there any way to use workhorse to make interfacing with file sizes bigger so they don't need to
    # be compressed? Is it acceptable to users to store decompressed data in object storage? Is it too costly?
    def default_file_size_limit
      Gitlab::CurrentSettings.current_application_settings.bulk_import_max_download_file_size.megabytes
    end

    # Before logging, we truncate the context to a reasonable length and scrub
    # any non-printable characters.
    def last_chunk_context
      @last_chunk_context.to_s.truncate(LAST_CHUNK_CONTEXT_CHAR_LIMIT).force_encoding('utf-8').scrub
    end
  end
end
