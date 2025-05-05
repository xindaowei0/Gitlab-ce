# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module ContentFetcher
      extend ActiveSupport::Concern

      ContentNotFoundError = Class.new(StandardError)

      class_methods do
        def fetch_content(refs:, query:, collection:, content_field: 'content')
          return { successful: [], failed: [] } if refs.empty?

          content_by_id = nil

          result = with_batch_handling(refs) do
            matches = ::ActiveContext.adapter.client.search(
              user: nil,
              collection: collection,
              query: query
            )

            content_by_id = matches.each_with_object({}) do |match, hash|
              hash[match['id']] = match[content_field]
            end

            refs
          end

          return result if result[:failed].any?

          with_per_ref_handling(refs) do |ref|
            unless content_by_id.key?(ref.identifier)
              raise ContentNotFoundError, "content not found for chunk with id: #{ref.identifier}"
            end

            ref.documents << { content: content_by_id[ref.identifier] }
          end
        end
      end
    end
  end
end
