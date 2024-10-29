# frozen_string_literal: true

module QA
  module Runtime
    # Helper class to create and store globally accessible test users
    #
    class UserStore
      InvalidAdminTokenError = Class.new(StandardError)

      class << self
        # Global admin client
        #
        # @return [QA::Runtime::API::Client]
        def admin_api_client
          return @admin_api_client if @admin_api_client

          info("Creating admin api client for api fabrications")

          if Env.admin_personal_access_token
            info("GITLAB_QA_ADMIN_ACCESS_TOKEN env variable is set, using it for default admin api fabrications")
            @admin_api_client = API::Client
              .new(:gitlab, personal_access_token: Env.admin_personal_access_token)
              .tap { |client| validate_admin_client!(client) }
          else
            warn("GITLAB_QA_ADMIN_ACCESS_TOKEN is not set, attempting to create admin token via ui")
            @admin_api_client = create_admin_access_client!(admin_user)
          end
        end

        # Global admin user
        #
        # @return [QA::Resource::User]
        def admin_user
          return @admin_user if @admin_user

          username = Env.admin_username.presence? || default_admin_username
          password = ENV.admin_password.presence? || default_admin_password

          @admin_user = QA::Resource::User.init do |user|
            user.username = username
            user.password = password
          end
        end

        private

        delegate :debug, :info, :warn, :error, to: Logger

        # Create admin access client and validate it
        #
        # @param [QA::Resource::User] user
        # @return [QA::Runtime::API::Client]
        def create_admin_access_client!(user)
          admin_token = Flow::Login.while_signed_in(as: user) do
            Resource::PersonalAccessToken.fabricate_via_browser_ui! { |pat| pat.user = user }.token
          end

          API::Client.new(:gitlab, personal_access_token: admin_token).tap do |client|
            validate_admin_client!(client)
            user.api_client = client
            user.reload!
          end
        end

        # Default admin user username
        #
        # @return [String]
        def default_admin_username
          debug("Explicit admin username not set, using default admin username 'root'")
          "root"
        end

        # Default admin user password
        #
        # @return [String]
        def default_admin_password
          debug("Explicit admin password not set, using default admin password '5iveL!fe'")
          "5iveL!fe"
        end

        # Validate if client belongs to an admin user
        #
        # @param [QA::Runtime::API::Client] client
        # @return [void]
        def validate_admin_client!(client)
          info("Validating admin access token")
          resp = API.get(API::Request.new(client, "/user").url)
          unless resp.code == API::HTTP_STATUS_OK
            raise InvalidAdminTokenError, "Failed to validate admin token: '#{resp.body}'"
          end

          is_admin = API.parse_body(resp)[:is_admin]
          raise InvalidAdminTokenError, "Admin token does not belong to admin user" unless is_admin
        end
      end
    end
  end
end
