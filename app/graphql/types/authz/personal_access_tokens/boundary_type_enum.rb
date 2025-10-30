# frozen_string_literal: true

module Types
  module Authz
    module PersonalAccessTokens
      class BoundaryTypeEnum < BaseEnum
        graphql_name 'PersonalAccessTokenPermissionBoundary'

        description 'Type of resource that the permission applies to.'

        value 'GROUP', value: 'group', description: 'Group.'
        value 'PROJECT', value: 'project', description: 'Project.'
        value 'USER', value: 'user', description: 'User.'
        value 'INSTANCE', value: 'instance', description: 'Instance.'
      end
    end
  end
end
