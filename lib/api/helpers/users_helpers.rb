# frozen_string_literal: true

module API
  module Helpers
    module UsersHelpers
      extend ActiveSupport::Concern
      extend Grape::API::Helpers

      params :optional_params_ee do
      end

      params :optional_index_params_ee do
      end

      def user_put_params
        @user_put_params ||= declared_params(include_missing: false)
      end

      # rubocop: disable CodeReuse/ActiveRecord
      def identity_put_params
        @identity_put_params ||= user_put_params.slice(*identity_attributes).except(:group_id_for_saml)
      end
      # rubocop: enable CodeReuse/ActiveRecord

      def identity_attributes
        [:provider, :extern_uid]
      end

      # rubocop: disable CodeReuse/ActiveRecord
      def find_identity(user)
        user.identities.find_by(provider: identity_put_params[:provider])
      end
      # rubocop: enable CodeReuse/ActiveRecord

      def post_params
        declared_params(include_missing: false)
      end
    end
  end
end

API::Helpers::UsersHelpers.prepend(EE::API::Helpers::UsersHelpers)