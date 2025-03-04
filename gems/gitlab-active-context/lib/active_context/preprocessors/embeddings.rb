# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module Embeddings
      extend ActiveSupport::Concern

      UNIT_PRIMITIVE = 'semantic_search_issue'

      class_methods do
        # TODO: error handling
        # TODO: deal with a single embedding
        def bulk_embeddings(refs)
          unless respond_to?(:embedding_content)
            raise IndexingError, "#{model_klass} class should implement :embedding_content method"
          end

          contents = refs.map { |ref| embedding_content(ref) }

          bulk_results = generate_embedding(contents)

          refs.each_with_index do |ref, index|
            ref.embedding = bulk_results[index]
          end

          refs
        rescue StandardError => e
          ::ActiveContext::Logger.exception(e)
          refs
        end

        def generate_embedding(content)
          Gitlab::Llm::VertexAi::Embeddings::Text
            .new(content, user: nil, tracking_context: { action: 'embedding' }, unit_primitive: UNIT_PRIMITIVE)
            .execute
        end
      end
    end
  end
end
