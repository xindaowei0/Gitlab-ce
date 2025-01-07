# frozen_string_literal: true

module ActiveContext
  module Databases
    module Concerns
      module Client
        DEFAULT_PREFIX = 'gitlab'
        ELASTIC_OPEN_TIMEOUT = 5
        ELASTIC_NO_RETRY = 0

        attr_reader :options

        def prefix
          options[:prefix] || DEFAULT_PREFIX
        end

        def search(_)
          raise NotImplementedError
        end

        def elasticsearch_config
          {
            adapter: :net_http,
            urls: options[:url],
            transport_options: {
              request: {
                timeout: options[:client_request_timeout],
                open_timeout: ELASTIC_OPEN_TIMEOUT
              }
            },
            randomize_hosts: true,
            retry_on_failure: options[:retry_on_failure] || ELASTIC_NO_RETRY
          }.compact
        end
      end
    end
  end
end
