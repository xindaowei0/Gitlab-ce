# frozen_string_literal: true

module ActiveContext
  module Chunking
    class BaseStrategy
      # Default no-op implementation returns single chunk
      def chunk(reference, content)
        [content.merge({ chunk_number: 0 })]
      end
    end
  end
end
