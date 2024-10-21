# frozen_string_literal: true

module Types
  class MemberAccessLevelEnum < BaseEnum
    graphql_name 'MemberAccessLevel'
    description 'Access level of a group or project member'

    # rubocop: disable Graphql/Descriptions -- These descriptions are needed by frontend and can't be restricted to
    # start with 'A' or 'The'.
    value 'GUEST', value: Gitlab::Access::GUEST,
      description: 'The Guest role is for users who need visibility into a project or group but should not have the ability to make changes, such as external stakeholders.' # rubocop:disable Layout/LineLength -- Long description
    value 'REPORTER', value: Gitlab::Access::REPORTER,
      description: 'The Reporter role is suitable for team members who need to stay informed about a project or group but do not actively contribute code.' # rubocop:disable Layout/LineLength -- Long description
    value 'DEVELOPER', value: Gitlab::Access::DEVELOPER,
      description: 'The Developer role strikes a balance between giving users the necessary access to contribute code while restricting sensitive administrative actions.' # rubocop:disable Layout/LineLength -- Long description
    value 'MAINTAINER', value: Gitlab::Access::MAINTAINER,
      description: 'The Maintainer role is primarily used for managing code reviews, approvals, and administrative settings for projects. This role can also manage project memberships.' # rubocop:disable Layout/LineLength -- Long description
    value 'OWNER', value: Gitlab::Access::OWNER,
      description: 'The Owner role is normally assigned to the individual or team responsible for managing and maintaining the group or creating the project. This role has the highest level of administrative control, and can manage all aspects of the group or project, including managing other Owners.' # rubocop:disable Layout/LineLength -- Long description
    # rubocop: enable Graphql/Descriptions
  end
end

Types::MemberAccessLevelEnum.prepend_mod_with('Types::MemberAccessLevelEnum')
