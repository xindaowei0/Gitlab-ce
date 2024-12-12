# frozen_string_literal: true

require 'opensearch'
require 'faraday_middleware/aws_sigv4'

module ActiveContext
  module Clients
    class Opensearch
      include ActiveContext::Concerns::Class::SearchClient

      delegate :ping, :info, :search, :count, :cat, :reindex, :delete_by_query,
        :indices, :delete, :cluster, :tasks, :bulk,
        to: :client

      def initialize
        @client = client
      end

      def client
        config, credentials, region = opensearch_config

        ::OpenSearch::Client.new(config) do |fmid|
          fmid.request(:aws_sigv4, credentials_provider: credentials, service: 'es', region: region)
        end
      end
    end
  end
end
