# frozen_string_literal: true
require 'magic'
require 'mime/types'

# This wraps calls to a gem which support mime type detection.
# We use the `ruby-magic` gem instead of `mimemagic` due to licensing issues
module Gitlab
  module Utils
    class MimeType
      class << self
        def from_io(io)
          return unless io.is_a?(IO) || io.is_a?(StringIO)

          mime_type = File.magic(io, Magic::MIME_TYPE)
          mime_type == 'inode/x-empty' ? nil : mime_type
        end

        def from_string(string)
          return unless string.is_a?(String)

          string.type
        end

        def from_filename(filename, called_from:, default: 'application/octet-stream')
          return default unless filename.is_a?(String)

          types = ::MIME::Types.type_for(filename)
          content_type = types.any? ? types.first.content_type : default

          # Temporarily log the detected content types as JSON to build the allowed content type list
          # https://gitlab.com/gitlab-org/gitlab/-/issues/444768
          ::Gitlab::AppJsonLogger.info(
            message: 'determined_mime_type_from_filename',
            determined_content_type: content_type,
            called_from: called_from
          )

          content_type
        end
      end
    end
  end
end
