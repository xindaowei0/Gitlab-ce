# frozen_string_literal: true

require "base64"

module Gitlab
  module Cng
    module Kubectl
      module Resources
        class Secret < Base
          # Generic Kubernetes secret resource.
          #
          # @param [String] resource_name
          # @param [String|Hash] key_or_hash
          #   - If it's a String, we assume a single key => data pair.
          #   - If it's a Hash, we assume multiple keys => data pairs.
          # @param [String, nil] data
          #   - When key_or_hash is a single String key, this is the secret data.
          #   - Otherwise ignored if key_or_hash is a Hash.
          def initialize(resource_name, key_or_hash, data = nil)
            super(resource_name)

            @multiple_keys = key_or_hash.is_a?(Hash)

            if @multiple_keys
              @data_hash = key_or_hash
            else
              @key = key_or_hash
              @data = data
            end
          end

          def json
            {
              kind: "Secret",
              apiVersion: "v1",
              type: secret_type,
              metadata: {
                name: resource_name
              },
              data: encoded_data
            }.to_json
          end

          private

          def encoded_data
            if @multiple_keys
              @data_hash.transform_values { |val| Base64.strict_encode64(val) }
            else
              { @key => Base64.strict_encode64(@data) }
            end
          end

          def secret_type
            if @multiple_keys &&
               @data_hash.keys.sort == ["tls.crt", "tls.key"]
              "kubernetes.io/tls"
            else
              "Opaque"
            end
          end
        end
      end
    end
  end
end
