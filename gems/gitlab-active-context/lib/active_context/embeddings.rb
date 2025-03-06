# frozen_string_literal: true

module ActiveContext
  class Embeddings
    def self.generate_embeddings(content)
      Gitlab::Llm::VertexAi::Embeddings::Text
        .new(content, user: nil, tracking_context: { action: 'embedding' }, unit_primitive: 'semantic_search_issue')
        .execute
    end
  end
end
