# frozen_string_literal: true

module Users
  module ImportUser
    class AuthorizedCreateService < ::Users::CreateService
      extend ::Gitlab::Utils::Override

      private

      override :build_class
      def build_class
        ::Users::ImportUser::AuthorizedBuildService
      end
    end
  end
end
