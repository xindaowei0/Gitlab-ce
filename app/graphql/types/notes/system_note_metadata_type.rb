# frozen_string_literal: true

module Types
  module Notes
    # rubocop: disable Graphql/AuthorizeTypes -- the read_note ability is checked at NoteType level already
    class SystemNoteMetadataType < BaseObject
      graphql_name 'SystemNoteMetadata'

      field :id, ::Types::GlobalIDType[::SystemNoteMetadata],
        null: false,
        description: 'Global ID of the specific system note metadata.'

      field :action, GraphQL::Types::String,
        null: true,
        description: 'System note metadata action.'
      field :description_version, ::Types::DescriptionVersionType,
        null: true,
        description: 'Version of the changed description.'
    end
    # rubocop: enable Graphql/AuthorizeTypes
  end
end
