# frozen_string_literal: true

module Import
  module PlaceholderReferences
    class MembershipSaveService
      include Services::ReturnServiceResponses

      def initialize(source_user:, access_level:, group: nil, project: nil)
        @reference = Import::PlaceholderReferenceForMember.new(
          source_user: source_user,
          namespace_id: source_user.namespace_id,
          group: group,
          project: project,
          access_level: access_level
        )
      end

      def execute
        return success(reference: reference) if reference.save

        error(reference.errors.full_messages, :bad_request)
      end

      private

      attr_reader :reference
    end
  end
end
