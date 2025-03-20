# frozen_string_literal: true

module Types
  module Projects
    class ProjectMetadataType < BaseObject
      graphql_name 'ProjectMetadata'

      implements ProjectInterface

      authorize :read_project_metadata
    end
  end
end
