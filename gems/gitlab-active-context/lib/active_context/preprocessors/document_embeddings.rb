# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module DocumentEmbeddings
      extend ActiveSupport::Concern

      IndexingError = Class.new(StandardError)

      # Vertex bulk limit is 250 so we choose a lower batch size
      # Gitlab::Llm::VertexAi::Embeddings::Text::BULK_LIMIT
      BATCH_SIZE = 100

      class_methods do
        def apply_document_embeddings(refs:, content_field:, target_field:, remove_content_field: true)
          refs.each do |ref|
            ref.documents.each_slice(BATCH_SIZE) do |docs_batch|
              contents = docs_batch.pluck(content_field)
              embeddings = ActiveContext::Embeddings.generate_embeddings(contents)

              docs_batch.each_with_index do |doc, index|
                doc[target_field] = embeddings[index]
                doc.delete(content_field) if remove_content_field
              end
            end
          end

          refs
        end
      end
    end
  end
end
