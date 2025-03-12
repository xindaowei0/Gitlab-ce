# frozen_string_literal: true

module Resolvers
  class NamespaceResolver < BaseResolver
    def self.target_type
      'namespace'
    end

    include FullPathResolver

    type Types::NamespaceType, null: true

    def resolve(full_path:)
      # TODO: limit namespace search
      model_by_full_path(Namespace, full_path, Namespace.where(organization: ::Current.organization))
    end
  end
end
