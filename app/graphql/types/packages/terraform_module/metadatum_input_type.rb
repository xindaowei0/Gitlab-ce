# frozen_string_literal: true

module Types
  module Packages
    module TerraformModule
      class MetadatumInputType < BaseObject
        graphql_name 'TerraformModuleMetadataInput'
        description 'Terraform module metadata input type'

        field :default, GraphQL::Types::String, null: true, description: 'Default value of the input field.'
        field :description, GraphQL::Types::String, null: true, description: 'Description of the input field.'
        field :name, GraphQL::Types::String, null: false, description: 'Name of the input field.'
        field :type, GraphQL::Types::String, null: false, description: 'Type of the input field.'
      end
    end
  end
end
