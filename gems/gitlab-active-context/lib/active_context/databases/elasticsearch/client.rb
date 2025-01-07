# frozen_string_literal: true

module ActiveContext
  module Databases
    module Elasticsearch
      class Client
        include ActiveContext::Databases::Concerns::Client

        def initialize(options)
          @options = options
        end

        def search(_query)
          res = client.search
          QueryResult.new(res)
        end

        def client
          ::Elasticsearch::Client.new(elasticsearch_config)
        end
      end
    end
  end
end
