# frozen_string_literal: true

module Gitlab
  module Import
    # Provides access to system users from a source GitLab instance.
    #
    # This class retrieves information about special system users (like ghost users)
    # from a source GitLab instance during import operations.
    class SourceSystemUsers
      def initialize(configuration)
        @configuration = configuration
      end

      # Returns the ID of the ghost user from the source instance.
      #
      # @return [String, nil] The numeric ID of the ghost user, or nil if not found
      #         or if an error occurred during the fetch operation.
      # @example
      #   system_users = Gitlab::Import::SourceSystemUsers.new(configuration)
      #   ghost_id = system_users.ghost_user_id
      #   # => "210"
      def ghost_user_id
        fetch_user_id("GHOST")
      end

      private

      attr_reader :configuration

      # Fetches the user ID for a specific system user type.
      #
      # Makes a GraphQL request to the source instance to find a user of the specified type,
      # then extracts and returns the numeric ID from the GlobalID.
      #
      # @param [String] type The user type to search for (e.g., "GHOST")
      # @return [String, nil] The numeric ID of the user as a string, or nil if:
      #   - The user was not found
      #   - The user has no ID
      #   - The GlobalID could not be parsed
      #   - An error occurred during the fetch operation
      def fetch_user_id(type)
        fetcher = Gitlab::Import::SourceUserFetchService.new(configuration)
        user = fetcher.find_user_by_type(type)

        if user && user["id"].present?
          global_id = GlobalID.parse(user["id"])
          global_id&.model_id
        end
      rescue StandardError => e
        ::Import::Framework::Logger.error(
          message: "Failed to fetch source #{type} user error: #{e}"
        )
        nil
      end
    end
  end
end
