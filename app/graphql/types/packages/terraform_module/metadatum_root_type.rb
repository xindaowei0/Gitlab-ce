# frozen_string_literal: true

module Types
  module Packages
    module TerraformModule
      class MetadatumRootType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- Already authorized in parent MetadatumType
        graphql_name 'TerraformModuleMetadataRoot'
        description 'Metadata for Terraform root module'

        field :dependencies, Types::Packages::TerraformModule::MetadatumDependenciesType, null: true,
          description: 'Dependencies of the submodule.'
        field :inputs, [Types::Packages::TerraformModule::MetadatumInputType], null: true,
          description: 'Inputs of the submodule.'
        field :outputs, [Types::Packages::TerraformModule::MetadatumOutputType], null: true,
          description: 'Outputs of the submodule.'
        field :readme, GraphQL::Types::String, null: true, description: 'Readme of the module.'
        field :resources, [GraphQL::Types::String], null: true, description: 'Resources of the submodule.'

        def readme
          banzai_options = {
            current_user: current_user,
            only_path: false,
            pipeline: :plain_markdown,
            allow_comments: false,
            skip_project_check: true
          }

          Banzai.render_and_post_process(object['readme'], banzai_options)
        end
      end
    end
  end
end
