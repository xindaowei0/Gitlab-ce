# frozen_string_literal: true

module Gitlab
  module Allowable
    def can?(user, ability, subject = :global, **opts)
      return false unless ::Authz::Token.allowed?(user, ability, subject)

      Ability.allowed?(user, ability, subject, **opts)
    end

    def can_all?(user, abilities, subject = :global, **opts)
      abilities.all? do |ability|
        can?(user, ability, subject, **opts)
      end
    end

    def can_any?(user, abilities, subject = :global, **opts)
      abilities.any? do |ability|
        can?(user, ability, subject, **opts)
      end
    end
  end
end
