# frozen_string_literal: true

module Types
  module Ci
    module PipelineCreation
      class InputType < BaseObject
        graphql_name 'CiPipelineCreationInput'

        description 'Input for pipeline creation'

        field :name, GraphQL::Types::String,
          null: false,
          description: 'Name of the input.'

        # TODO: continue with other attributes
      end
    end
  end
end
