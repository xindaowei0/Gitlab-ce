# frozen_string_literal: true

module Types
  module Packages
    module TerraformModule
      class MetadatumFieldsType < BaseObject # rubocop:disable Graphql/AuthorizeTypes -- This type is used for package metadata
        graphql_name 'TerraformModuleMetadataFields'
        description 'Terraform module metadata fields type'

        # rubocop:disable Graphql/JSONType -- submodules & examples hashes have dynamic keys
        field :examples, GraphQL::Types::JSON, null: true, description: 'Examples of the module.'
        field :root, Types::Packages::TerraformModule::MetadatumRootType, null: false,
          description: 'Root module.'
        field :submodules, GraphQL::Types::JSON, null: true, description: 'Submodules of the module.'
        # rubocop:enable Graphql/JSONType

        def examples = convert_to_html(object['examples'])
        def submodules = convert_to_html(object['submodules'])

        private

        def convert_to_html(modules)
          return unless modules

          banzai_options = {
            current_user: current_user,
            only_path: false,
            pipeline: :plain_markdown,
            allow_comments: false,
            skip_project_check: true
          }

          modules.each_value do |mod|
            next unless mod['readme']

            mod['readme'] = Banzai.render_and_post_process(mod['readme'], banzai_options)
          end
        end
      end
    end
  end
end
