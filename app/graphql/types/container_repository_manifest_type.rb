# frozen_string_literal: true

module Types
  class ContainerRepositoryManifestType < BaseObject
    graphql_name 'ContainerRepositoryManifest'

    description 'A manifest from a container repository'

    authorize :read_container_image

    expose_permissions Types::PermissionTypes::ContainerRepository

    field :payload, GraphQL::Types::String, description: 'JSON payload of the manifest.'
  end
end
