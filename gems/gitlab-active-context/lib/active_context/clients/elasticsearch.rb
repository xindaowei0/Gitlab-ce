# frozen_string_literal: true

module ActiveContext
  module Clients
    class Elasticsearch
      include ActiveContext::Concerns::Class::SearchClient
      extend ::ActiveSupport::Concern

      delegate :ping, :info, :search, :count, :cat, :reindex, :delete_by_query,
        :indices, :delete, :cluster, :tasks, :bulk,
        to: :client

      def initialize
        @client = client
      end

      def client
        ::Elasticsearch::Client.new(elasticsearch_config)
      end
    end
  end
end
