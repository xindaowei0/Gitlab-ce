# frozen_string_literal: true

module QA
  module Runtime
    module API
      class Client
        attr_reader :user

        def initialize(personal_access_token: nil, user: nil)
          @personal_access_token = personal_access_token
          @user = user
          return unless user.nil? && personal_access_token.nil?

          raise ArgumentError, "either user or personal_access_token must be provided"
        end

        # Personal access token
        #
        # @return [String]
        def personal_access_token
          @personal_access_token ||= create_personal_access_token
        end

        private

        # Create PAT
        #
        # Use api if admin personal access token is present and skip any UI actions otherwise perform creation via UI
        #
        # @return [String]
        def create_personal_access_token
          Resource::PersonalAccessToken.fabricate_via_api! do |pat|
            pat.api_client = UserStore.admin_api_client
            pat.user = user
          end.token
        rescue UserStore::InvalidAdminTokenError
          Flow::Login.while_signed_in_as_user(as: user) do
            Resource::PersonalAccessToken.fabricate_via_browser_ui! do |pat|
              pat.user = user
            end.token
          end
        end
      end
    end
  end
end
