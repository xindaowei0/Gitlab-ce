# frozen_string_literal: true

module Resolvers
  class ContainerRepositoryManifestsResolver < BaseResolver
    type Types::ContainerRepositoryManifestType, null: true

    argument :repository_id,
      ::Types::GlobalIDType[::ContainerRepository],
      required: true,
      description: 'Global ID of the manifest\'s repository.'

    argument :reference, GraphQL::Types::String,
      required: true,
      description: 'Tag name or digest of the manifest.'

    def resolve(repository_id: nil, reference: nil)
      repository = GitlabSchema.find_by_gid(repository_id).sync
      return unless repository

      ContainerRegistry::Manifest.new(repository, reference)
    end
  end
end
