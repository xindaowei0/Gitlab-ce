# frozen_string_literal: true

module Types
  module Users
    class GroupCalloutType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- follows the UserCalloutType
      graphql_name 'UserGroupCallout'

      field :dismissed_at, Types::TimeType, null: true,
            description: 'Date when the callout was dismissed.'
      field :group_id, ::Types::GlobalIDType[::Group], null: true,
            description: 'Group id that the callout applies.'
      field :feature_name, Users::GroupCalloutFeatureNameEnum, null: true,
            description: 'Name of the feature that the callout is for.'
    end
  end
end
