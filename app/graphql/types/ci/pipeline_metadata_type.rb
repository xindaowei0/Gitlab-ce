# frozen_string_literal: true

module Types
  module Ci
    class PipelineMetadataType < BaseObject
      graphql_name 'PipelineMetadata'

      implements PipelineInterface

      authorize :read_pipeline_metadata
    end
  end
end
