# frozen_string_literal: true
# ActiveContext::Migration::Dictionary.migrations.last.new.migrate!
module ActiveContext
  module Databases
    module Elasticsearch
      class Client
        include ActiveContext::Databases::Concerns::Client

        delegate :bulk, :delete_by_query, to: :client

        OPEN_TIMEOUT = 5
        NO_RETRY = 0

        def initialize(options)
          @options = options
        end

        def search(collection:, query:)
          raise ArgumentError, "Expected Query object, you used #{query.class}" unless query.is_a?(ActiveContext::Query)

          es_query = Processor.transform(collection, query)
          res = client.search(index: collection, body: es_query)
          QueryResult.new(res)
        end

        def client
          ::Elasticsearch::Client.new(elasticsearch_config)
        end

        private

        def elasticsearch_config
          {
            adapter: :typhoeus,
            urls: options[:url],
            transport_options: {
              request: {
                timeout: options[:client_request_timeout],
                open_timeout: OPEN_TIMEOUT
              }
            },
            randomize_hosts: true,
            retry_on_failure: options[:retry_on_failure] || NO_RETRY,
            log: options[:debug],
            debug: options[:debug],
            # tgao
            api_key: 'cmtMMjhwVUJMYzVaOWdzcEsxVlg6aVgwYmg3M2ZUa1dDRm51VGZHOFF4UQ=='
          }.compact
        end
      end
    end
  end
end
