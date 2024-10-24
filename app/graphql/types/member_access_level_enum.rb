# frozen_string_literal: true

module Types
  class MemberAccessLevelEnum < BaseEnum
    graphql_name 'MemberAccessLevel'
    description 'Access level of a group or project member'

    value 'GUEST', value: Gitlab::Access::GUEST, description: Gitlab::Access.option_descriptions[Gitlab::Access::GUEST]
    value 'REPORTER', value: Gitlab::Access::REPORTER,
      description: Gitlab::Access.option_descriptions[Gitlab::Access::REPORTER]
    value 'DEVELOPER', value: Gitlab::Access::DEVELOPER,
      description: Gitlab::Access.option_descriptions[Gitlab::Access::DEVELOPER]
    value 'MAINTAINER', value: Gitlab::Access::MAINTAINER,
      description: Gitlab::Access.option_descriptions[Gitlab::Access::MAINTAINER]
    value 'OWNER', value: Gitlab::Access::OWNER, description: Gitlab::Access.option_descriptions[Gitlab::Access::OWNER]
  end
end

Types::MemberAccessLevelEnum.prepend_mod_with('Types::MemberAccessLevelEnum')
