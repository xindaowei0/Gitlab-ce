# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module Embeddings
      extend ActiveSupport::Concern

      IndexingError = Class.new(StandardError)

      # Vertex bulk limit is 250 so we choose a lower batch size
      # Gitlab::Llm::VertexAi::Embeddings::Text::BULK_LIMIT
      BATCH_SIZE = 100

      class_methods do
        def bulk_embeddings(refs)
          batch = []
          processed_refs = {}

          refs.each do |ref|
            chunked_data = ref.as_chunked_json
            processed_refs[ref] = chunked_data

            chunked_data.each do |chunk|
              content = get_content(chunk, ref)

              batch << { content: content, ref: ref, chunk: chunk }

              if batch.size >= BATCH_SIZE
                process_batch(batch)
                batch = []
              end
            end
          end

          process_batch(batch)

          processed_refs.each do |ref, chunked_data|
            ref.instance_variable_set(:@chunked_data, chunked_data)
          end

          refs
        rescue StandardError => e
          ::ActiveContext::Logger.exception(e)
          refs
        end

        private

        def get_content(chunk, ref)
          return chunk[:content] if chunk[:content]

          unless self.respond_to?(:embedding_content)
            raise IndexingError, "#{self} should define :embedding_content method or use a chunker"
          end

          self.embedding_content(ref)
        end

        def process_batch(batch)
          return if batch.empty?

          contents = batch.map { |item| item[:content] }
          embeddings = ActiveContext::Embeddings.generate_embeddings(contents)

          batch.each_with_index do |item, index|
            item[:chunk][:embeddings] = embeddings[index]
          end
        end
      end
    end
  end
end
