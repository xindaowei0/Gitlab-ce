# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module Embeddings
      extend ActiveSupport::Concern

      class IndexingError < StandardError; end

      BATCH_SIZE = 100

      class_methods do
        # TODO: deal with a single embedding
        def bulk_embeddings(refs)
          unless self.respond_to?(:embedding_content)
            raise IndexingError, "#{self} should implement :embedding_content method"
          end

          refs.each_slice(BATCH_SIZE) do |batch|
            contents = batch.map { |ref| embedding_content(ref) }
            embeddings = ActiveContext::Embeddings.generate_embeddings(contents)

            batch.each_with_index do |ref, index|
              ref.embedding = embeddings[index]
            end
          end

          refs
        rescue StandardError => e
          ::ActiveContext::Logger.exception(e)
          byebug
          refs
        end
      end
    end
  end
end
