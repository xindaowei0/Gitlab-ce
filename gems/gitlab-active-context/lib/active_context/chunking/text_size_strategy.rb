# frozen_string_literal: true

module ActiveContext
  module Chunking
    class TextSizeStrategy < BaseStrategy
      attr_reader :max_chunk_size

      def initialize(max_chunk_size:)
        @max_chunk_size = max_chunk_size
      end

      def chunk(reference, content)
        text_content = extract_text_content(reference)
        chunks = split_text(text_content)

        chunks.map.with_index do |chunk_text, index|
          {
            chunk_number: index,
            content: chunk_text
          }.merge(content).with_indifferent_access
        end
      end

      private

      def extract_text_content(reference)
        unless reference.class.respond_to?(:chunking_content)
          raise NotImplementedError, "#{reference.class} must implement :chunking_content class method"
        end

        reference.class.chunking_content(reference)
      end

      def split_text(text)
        return [text] if text.bytesize <= max_chunk_size

        chunks = []
        current_chunk = String.new
        current_size = 0

        text.split(/\s+/).each do |word|
          word_size = word.bytesize + 1 # +1 for the space

          if current_size + word_size > max_chunk_size
            chunks << current_chunk.strip
            current_chunk = String.new
            current_size = 0
          end

          current_chunk << word << ' '
          current_size += word_size
        end

        chunks << current_chunk.strip if current_chunk.strip.length > 0
        chunks
      end
    end
  end
end
