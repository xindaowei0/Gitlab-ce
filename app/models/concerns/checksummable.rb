# frozen_string_literal: true

module Checksummable
  extend ActiveSupport::Concern

  class_methods do
    def crc32(data)
      Zlib.crc32(data)
    end

    def sha256_hexdigest(path)
      # Only checksum first 5M of large files
      if File.size(path) >= LARGE_FILE_SIZE
        chunk = File.open(path).read(LARGE_FILE_SIZE)
        sha = Digest::SHA256.new
        sha << chunk
        sha.hexdigest
      else
        ::Digest::SHA256.file(path).hexdigest
      end
    end

    def md5_hexdigest(path)
      ::Digest::MD5.file(path).hexdigest
    end
  end
end
