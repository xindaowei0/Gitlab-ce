# frozen_string_literal: true

module Gitlab
  module Faraday
    # Faraday Middleware that adds 'Accept-Encoding' => 'identity' to disable Net/HTTP
    # auto decompression of gzip responses
    class DisableDecompressionMiddleware < Faraday::Middleware
      def call(env)
        env[:request_headers]['Accept-Encoding'] = 'identity' if env[:request_headers]['Accept-Encoding'].blank?
        @app.call(env)
      end
    end
  end
end
