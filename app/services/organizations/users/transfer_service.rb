# frozen_string_literal: true

module Organizations
  module Users
    class TransferService
      include Shared::TransferUsers
      include Shared::ValidateUserTransfer

      def initialize(group:, new_organization:, current_user:)
        @group = group
        @new_organization = new_organization
        @current_user = current_user
      end

      def execute
        return ServiceResponse.error(message: cannot_transfer_users_error) unless can_transfer_users?

        User.transaction do
          transfer_users
        end

        ServiceResponse.success
      rescue StandardError => e
        ServiceResponse.error(message: e.message)
      end

      private

      def users
        group.users_with_descendants
      end

      attr_reader :group, :new_organization, :current_user
    end
  end
end
