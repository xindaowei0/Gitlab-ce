# frozen_string_literal: true

module ActiveContext
  module Preprocessors
    module Chunking
      extend ActiveSupport::Concern

      class_methods do
        def chunk(refs:, chunker:, chunk_on:)
          refs.each do |ref|
            chunker.content = ref.send(chunk_on) # rubocop: disable GitlabSecurity/PublicSend -- method is defined elsewhere
            chunker.instance_variable_set(:@reference, ref)

            chunks = chunker.chunks

            ref.documents = chunks
          end

          refs
        rescue StandardError => e
          ErrorHandler.log_and_raise_error(e)
        end
      end
    end
  end
end
