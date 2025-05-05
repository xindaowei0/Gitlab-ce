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
        def apply_embeddings(
          refs:,
          content_field: :content,
          content_method: nil,
          remove_content: true
        )
          with_batch_handling(refs) do
            docs_to_process = refs.flat_map do |ref|
              next unless ref.embedding_versions.any?

              initialize_documents!(ref, content_method, content_field)

              ref.documents.map do |doc|
                {
                  ref: ref,
                  doc: doc,
                  versions: ref.embedding_versions
                }
              end
            end

            docs_to_process.each_slice(BATCH_SIZE) do |batch|
              version_groups = batch.group_by { |item| item[:versions].map { |v| [v[:field], v[:model]] }.sort }

              version_groups.each_value do |items|
                versions = items.first[:versions]
                contents = items.map { |item| item[:doc][:content] }

                embeddings_by_version = generate_embeddings_for_each_version(versions, contents)

                items.each.with_index do |item, index|
                  versions.each do |version|
                    item[:doc][version[:field]] = embeddings_by_version[version[:field]][index]
                  end

                  item[:doc].delete(content_field) if remove_content
                end
              end
            end

            refs
          end
        end

        def initialize_documents!(ref, content_method, content_field)
          return unless content_method && ref.respond_to?(content_method)

          ref.documents << {} if ref.documents.empty?

          ref.documents.each do |doc|
            next if doc.key?(content_field)

            doc[content_field] = ref.send(content_method) # rubocop: disable GitlabSecurity/PublicSend -- method is defined elsewhere
          end
        end

        def generate_embeddings_for_each_version(versions, contents)
          versions.each_with_object({}) do |version, embeddings_by_version|
            embedding = ActiveContext::Embeddings.generate_embeddings(contents, model: version[:model])
            embeddings_by_version[version[:field]] = embedding
          end
        end
      end
    end
  end
end
