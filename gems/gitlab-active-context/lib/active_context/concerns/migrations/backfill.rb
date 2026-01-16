# frozen_string_literal: true

module ActiveContext
  module Concerns
    module Migrations
      module Backfill
        extend ActiveSupport::Concern

        BATCH_SIZE = 1000

        def migrate!
          process_batch!
        end

        def completed?
          !any_documents_missing_field?
        end

        private

        def any_documents_missing_field?
          search_for_missing_docs(limit: 1).any?
        end

        def process_batch!
          search_for_missing_docs(limit: BATCH_SIZE).each { |result| enqueue_reference(result) }
        end

        def search_for_missing_docs(limit:)
          query = build_missing_fields_query.limit(limit)
          collection_class.search(user: nil, query: query)
        end

        def build_missing_fields_query
          queries = field_names.map { |name| ActiveContext::Query.missing(name) }
          if queries.size == 1
            queries.first
          else
            queries.reduce { |combined, query| ActiveContext::Query.or(combined, query) }
          end
        end

        def field_names
          raise NotImplementedError, "#{self.class.name} must implement #field_names"
        end

        def collection_class
          raise NotImplementedError, "#{self.class.name} must implement #collection_class"
        end

        def enqueue_reference(document)
          raise NotImplementedError, "#{self.class.name} must implement #enqueue_reference"
        end
      end
    end
  end
end
