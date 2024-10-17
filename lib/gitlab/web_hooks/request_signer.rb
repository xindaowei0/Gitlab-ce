# frozen_string_literal: true

module Gitlab
  module WebHooks
    class RequestSigner
      # Initializes a new RequestSigner object.
      #
      # @param data [String] the data to be signed, typically the request body
      # @param token [String] the signing token
      def initialize(data, token)
        @body = data
        @timestamp = Time.now.to_i.to_s
        @signing_token = token
      end

      # Generates the headers required for the request.
      #
      # @return [Hash] a hash containing the 'X-Gitlab-Signature' and 'X-Gitlab-Signature-Timestamp' headers
      def headers
        raise ArgumentError, 'signing_token is blank' unless signing_token.present?

        {
          Gitlab::WebHooks::GITLAB_SIGNATURE => sign,
          Gitlab::WebHooks::GITLAB_SIGNATURE_TIMESTAMP => timestamp
        }
      end

      private

      def key
        "#{signing_token}:#{timestamp}:#{body}"
      end

      def sign
        OpenSSL::HMAC.hexdigest("SHA256", key, body)
      end

      attr_reader :body, :timestamp, :signing_token
    end
  end
end
