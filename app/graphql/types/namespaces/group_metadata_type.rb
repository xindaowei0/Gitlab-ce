# frozen_string_literal: true

module Types
  module Namespaces
    class GroupMetadataType < BaseObject
      graphql_name 'GroupMetadata'

      implements Namespaces::GroupInterface

      authorize :read_group_metadata
    end
  end
end
