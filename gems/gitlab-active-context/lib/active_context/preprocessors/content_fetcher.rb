# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module ContentFetcher
      extend ActiveSupport::Concern

      class_methods do
        def fetch_content(refs:, query:, collection:, content_field: 'content')
          matches = ::ActiveContext.adapter.client.search(
            user: nil,
            collection: collection,
            query: query
          )

          content_by_id = matches.each_with_object({}) do |match, hash|
            hash[match['ref_id']] = match[content_field]
          end

          refs.each do |ref|
            identifier = ref.identifier # should this be unique identifier?
            if content_by_id.key?(identifier)
              ref.documents << { content: content_by_id[identifier] }
            else
              raise StandardError, "#{content_field} not found for chunk with id: #{identifier}"
            end
          end

          refs
        rescue StandardError => e
          ErrorHandler.log_and_raise_error(e)
        end
      end
    end
  end
end
