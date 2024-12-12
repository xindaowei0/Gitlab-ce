# frozen_string_literal: true

module ActiveContext
  module Concerns
    module Class
      module SearchClient
        OPEN_TIMEOUT = 5
        NO_RETRY = 0

        def elasticsearch_config
          base_config
        end

        def opensearch_config
          return base_config unless config[:aws]

          credentials = resolve_aws_credentials
          region = config[:aws_region]

          [base_config, credentials, region]
        end

        def base_config
          {
            adapter: :net_http,
            urls: config[:url],
            transport_options: {
              request: {
                timeout: config[:client_request_timeout],
                open_timeout: OPEN_TIMEOUT
              }
            },
            randomize_hosts: true,
            retry_on_failure: config[:retry_on_failure] || NO_RETRY
          }.compact
        end

        def resolve_aws_credentials
          static_credentials = ::Aws::Credentials.new(config[:aws_access_key], config[:aws_secret_access_key])

          return static_credentials if static_credentials&.set?

          aws_credential_provider = ::Aws::CredentialProviderChain.new.resolve
          aws_credential_provider if aws_credential_provider&.set?
        end

        def config
          @config ||= ActiveContext::Config.current_connection
        end
      end
    end
  end
end
