# frozen_string_literal: true

module Types
  module Import
    # rubocop:disable GraphQL/ExtractType -- no need to extra allowed types into a seperate field
    class SourceUserType < BaseObject
      graphql_name 'ImportSourceUser'

      authorize :admin_import_source_user

      field :id,
        Types::GlobalIDType[::Import::SourceUser],
        null: false,
        description: 'Global ID of the import source user.'

      field :placeholder_user,
        Types::UserType,
        null: true,
        description: 'Placeholder user associated with the import source user.'

      field :reassign_to_user,
        Types::UserType,
        null: true,
        description: 'User that contributions are assigned to.'

      field :reassigned_by_user,
        Types::UserType,
        null: true,
        description: 'User that reassigned the `reassignToUser`.'

      field :source_user_identifier,
        GraphQL::Types::String,
        null: false,
        description: 'ID of the user in the source.'

      field :source_username,
        GraphQL::Types::String,
        null: true,
        description: 'Username of user in the source.'

      field :source_name,
        GraphQL::Types::String,
        null: true,
        description: 'Name of user in the source.'

      field :source_hostname,
        GraphQL::Types::String,
        null: false,
        description: 'Source hostname.'

      field :import_type,
        Types::Import::ImportSourceEnum,
        null: false,
        description: 'Name of the importer.'

      field :status,
        Types::Import::SourceUserStatusEnum,
        null: false,
        description: 'Status of the import source user.'
    end
    # rubocop:enable GraphQL/ExtractType
  end
end
