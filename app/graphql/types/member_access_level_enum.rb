# frozen_string_literal: true

module Types
  class MemberAccessLevelEnum < BaseEnum
    graphql_name 'MemberAccessLevel'
    description 'Access level of a group or project member'

    def self.descriptions
      Gitlab::Access.option_descriptions
    end

    Gitlab::Access.options_with_owner.each do |key, value|
      value key.upcase.tr(' ', '_'), value: value, description: descriptions[value]
    end

    # Add SECURITY_MANAGER explicitly when not already included in options
    # This ensures it's always available in GraphQL
    # Will be removed during feature flag rollout
    unless Gitlab::Access.options_with_owner.value?(::Gitlab::Access::SECURITY_MANAGER)
      value 'SECURITY_MANAGER', value: ::Gitlab::Access::SECURITY_MANAGER,
        description: descriptions[::Gitlab::Access::SECURITY_MANAGER]
    end
  end
end

Types::MemberAccessLevelEnum.prepend_mod_with('Types::MemberAccessLevelEnum')
