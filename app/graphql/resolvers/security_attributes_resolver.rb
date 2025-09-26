# frozen_string_literal: true

module Resolvers
  module Security
    class AttributesResolver < BaseResolver
      type ::Types::Security::AttributeType.connection_type, null: true

      def resolve
        project = object.is_a?(::Project) ? object : object.try(:project)
        return ::Security::Attribute.none unless project
        return ::Security::Attribute.none unless Ability.allowed?(current_user, :read_security_attribute, project)

        project.security_attributes.include_category
      end
    end
  end
end
