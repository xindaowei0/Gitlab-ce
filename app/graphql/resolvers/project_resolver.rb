# frozen_string_literal: true

module Resolvers
  class ProjectResolver < BaseResolver
    def self.target_type
      'project'
    end

    include FullPathResolver

    type Types::ProjectType, null: true

    def resolve(full_path:)
      # TODO: limit project search
      model_by_full_path(Project, full_path, Project.where(organization: ::Current.organization))
    end

    def self.complexity_multiplier(args)
      0
    end
  end
end
