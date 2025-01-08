# frozen_string_literal: true

module Types
  module Ci
    class PipelineCreationStatusType < BaseObject
      graphql_name 'PipelineCreationStatus'
      description 'Status of an asynchronous pipeline creation request'

      authorize :read_project

      field :status, GraphQL::Types::String,
        null: false,
        description: 'Current status of the pipeline creation.'

      field :pipeline_id, GraphQL::Types::Int,
        null: true,
        description: 'ID of the created pipeline if creation was successful.'

      field :error_message, GraphQL::Types::String,
        null: true,
        description: 'Error message if pipeline creation failed.'
    end
  end
end
