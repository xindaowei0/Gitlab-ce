# frozen_string_literal: true

module Mutations
  module Ci
    module PipelineCreation
      class FetchStatus

        argument :id, GraphQL::Types::ID,
          required: true,
          description: 'Pipeline creation ID'

        field :status,
          GraphQL::Types::String,
          null: false,
          description: 'Pipeline Creation status'

        def resolve(id:)
          redis_key = "ci:pipeline_creation:{#{id}}:status"

          { status: Rails.cache.fetch(redis_key) }
        end
      end
    end
  end
end
