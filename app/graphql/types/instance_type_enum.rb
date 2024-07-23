# frozen_string_literal: true

module Types
  class InstanceTypeEnum < BaseEnum
    graphql_name 'InstanceType'
    description 'The type of GitLab Instance.'

    value 'SAAS', 'Instance is hosted on gitlab.com.'
    value 'SELF_MANAGED', 'Instance is hosted on premise.'
  end
end
