# frozen_string_literal: true

module Types
  module Packages
    module TerraformModule
      class MetadatumDependenciesType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- Already authorized in parent
        graphql_name 'TerraformModuleMetadataDependencies'
        description 'Terraform module metadata dependencies'

        field :modules, [Types::Packages::TerraformModule::MetadatumDependencyType], null: true,
          description: 'Modules of the module.'
        field :providers, [Types::Packages::TerraformModule::MetadatumDependencyType], null: true,
          description: 'Providers of the module.'
      end
    end
  end
end
