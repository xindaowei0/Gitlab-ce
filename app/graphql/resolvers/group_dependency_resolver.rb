module Resolvers
  class GroupDependencyResolver < BaseResolver
    type Types::GroupDependencyType.connection_type, null: true

    def resolve(**args)
      ::Sbom::Occurrence.first(200)
    end
  end
end
