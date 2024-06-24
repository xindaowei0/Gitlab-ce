# frozen_string_literal: true

module Users
  module ImportUser
    class AuthorizedBuildService < ::Users::BuildService
      extend ::Gitlab::Utils::Override

      private

      override :allowed_user_type?
      def allowed_user_type?
        super || import_user?
      end

      override :validate_access!
      def validate_access!
        # no-op
      end

      override :signup_params
      def signup_params
        super + [:skip_confirmation, :external, :provisioned_by_group_id]
      end

      override :admin_create_params
      def admin_create_params
        super + [:provisioned_by_group_id]
      end

      override :build_identity
      def build_identity
        user.provisioned_by_group_id = params[:provisioned_by_group_id]

        super
      end

      def import_user?
        user_params[:user_type]&.to_sym == :import_user
      end
    end
  end
end
