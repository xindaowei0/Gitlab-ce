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

        def from_filename(filename)
          return unless filename.is_a?(String)

          types = ::MIME::Types.type_for(filename)

          return unless types.present?

          types.first.content_type
        end
      end
    end
  end
end
