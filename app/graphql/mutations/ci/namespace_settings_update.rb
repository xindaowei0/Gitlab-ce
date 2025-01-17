# frozen_string_literal: true

module Mutations
  module Ci
    class NamespaceSettingsUpdate < BaseMutation
      graphql_name 'NamespaceSettingsUpdate'

      include ResolvesNamespace

      authorize :admin_namespace

      argument :full_path, GraphQL::Types::ID,
        required: true,
        description: 'Full path of the namespace the settings belong to.'
      argument :pipeline_variables_default_role, GraphQL::Types::String,
        required: false,
        description: copy_field_description(Types::Ci::NamespaceSettingType, :pipeline_variables_default_role)

      field :namespace_settings,
        Types::Ci::NamespaceSettingType,
        null: false,
        description: 'Namespace settings after mutation.'

      def resolve(full_path:, **args)
        namespace = authorized_find!(full_path)

        settings = namespace.namespace_settings

        settings.update(args)

        {
          namespace_settings: settings,
          errors: errors_on_object(settings)
        }
      end

      private

      def find_object(full_path)
        resolve_namespace(full_path: full_path)
      end
    end
  end
end
