# frozen_string_literal: true

module Import
  module SourceUsers
    class KeepAllAsPlaceholderService < BaseService
      def initialize(namespace, current_user:)
        @namespace = namespace
        @current_user = current_user
      end

      def execute
        return error_invalid_permissions unless current_user.can?(:admin_namespace, namespace)

        updated_source_user_count = namespace.import_source_users.by_statuses(
          Import::SourceUser::STATUSES.slice(*Import::SourceUser::REASSIGNABLE_STATUSES).values
        ).update_all(
          status: Import::SourceUser::STATUSES[:keep_as_placeholder],
          reassign_to_user_id: nil,
          reassigned_by_user_id: current_user.id
        )

        ServiceResponse.success(payload: updated_source_user_count)
      end

      private

      attr_reader :namespace
    end
  end
end
