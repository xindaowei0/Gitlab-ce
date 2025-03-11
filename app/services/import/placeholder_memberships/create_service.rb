# frozen_string_literal: true

module Import
  module PlaceholderMemberships
    class CreateService
      include Services::ReturnServiceResponses

      def initialize(source_user:, access_level:, expires_at: nil, group: nil, project: nil)
        @reference = Import::Placeholders::Membership.new(
          source_user: source_user,
          namespace_id: source_user.namespace_id,
          group: group,
          project: project,
          expires_at: expires_at,
          access_level: access_level
        )
      end

      def execute
        return success(reference: reference) if reference.save
        return log_duplicate_membership if reference.errors.full_messages.first == 'Project has already been taken'

        error(reference.errors.full_messages, :bad_request)
      end

      private

      attr_reader :reference

      def log_duplicate_membership
        logger.info(
          message: 'Project has already been taken. Skipping placeholder membership creation',
          reference: reference
        )
      end

      def logger
        @logger ||= ::Import::Framework::Logger.build
      end
    end
  end
end
