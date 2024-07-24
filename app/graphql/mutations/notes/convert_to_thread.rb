# frozen_string_literal: true

module Mutations
  module Notes
    class ConvertToThread < Mutations::Notes::Base
      graphql_name 'NoteConvertToThread'

      description 'Convert a standard comment to a resolvable thread.'

      # This mutation differs from the update note mutations as it checks the
      # `resolve_note` permission, and doesn't allow updating a note's `body`.
      authorize :resolve_note

      argument :id,
        Types::GlobalIDType[Note],
        loads: Types::Notes::NoteType,
        as: :note,
        required: true,
        description: 'Global ID of the Note to convert.'

      def resolve(note:)
        authorize!(note)

        discussion = note.to_discussion

        unless discussion.can_convert_to_discussion?
          raise Gitlab::Graphql::Errors::ArgumentError, 'Note cannot be converted to a resolvable thread'
        end

        discussion = discussion.convert_to_discussion!

        if discussion.save
          { note: discussion.first_note, errors: [] }
        else
          { errors: errors_on_object(discussion.first_note) }
        end
      end
    end
  end
end
