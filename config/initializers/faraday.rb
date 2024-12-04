# frozen_string_literal: true

::Faraday::Request.register_middleware(gitlab_error_callback: -> { ::Gitlab::Faraday::ErrorCallback })

module Faraday
  class Connection
    alias_method :original_initialize, :initialize

    def initialize(*args, &block)
      original_initialize(*args) do |builder|
        builder.use GitLab::Faraday::DisableGzipDecompressionMiddleware
        yield(builder) if block
      end
    end
  end
end
