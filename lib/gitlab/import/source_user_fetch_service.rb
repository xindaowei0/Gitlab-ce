# frozen_string_literal: true

module Gitlab
  module Import
    # Service for fetching user information from a source GitLab instance via GraphQL API.
    #
    # This service is primarily used during import processes to retrieve additional
    # information about users in the source instance, such as their user type
    # (regular user, ghost, placeholder, etc.).
    class SourceUserFetchService
      def initialize(configuration)
        @configuration = configuration
      end

      # Searches for users matching the given search term and returns their information.
      #
      # Makes a GraphQL request to the source instance to search for users by username,
      # name, or email. This is useful for finding special users like ghost users
      # during import when you don't know the exact username format.
      #
      # @param [String] search_term The term to search for (e.g., "ghost")
      # @return [Array<Hash>] Array of user data hashes containing id, username, and type
      #
      # @example
      #   fetcher = Import::SourceUserFetchService.new(configuration)
      #   ghost_users = fetcher.search_users("ghost")
      #
      #   #=>
      #   [
      #     {
      #         "id": "gid://gitlab/User/222",
      #         "username": "ghost_placeholder_n1z87g",
      #         "type": "PLACEHOLDER"
      #     },
      #     {
      #         "id": "gid://gitlab/User/210",
      #         "username": "ghost",
      #         "type": "GHOST"
      #     }
      #   ]
      def search_users(search_term)
        query = <<~GRAPHQL
          {
            users(search: "#{search_term}") {
              nodes {
                id
                username
                type
              }
            }
          }
        GRAPHQL

        response = client.execute(query: query)
        response.dig('data', 'users', 'nodes') || []
      end

      # Finds a user with the specified type from the source GitLab instance.
      #
      # Searches for users with a name matching the type parameter and then
      # filters to find the first user that has the exact matching type.
      # This is useful for finding system users like ghost, human or project_bot.
      #
      # @param [String] type The user type to search for (e.g., "GHOST", "HUMAN", "PLACEHOLDER")
      # @return [Hash, nil] The first matching user as a hash.
      #
      # @example
      #   fetcher = Gitlab::Import::SourceUserFetchService.new(configuration)
      #   ghost_user = fetcher.find_user_by_type("GHOST")
      #
      #   #=>
      #   {
      #     "id": "gid://gitlab/User/210",
      #     "username": "ghost",
      #     "type": "GHOST"
      #   }
      def find_user_by_type(type)
        users = search_users(type)
        users.find { |user| user["type"] == type }
      end

      private

      attr_reader :configuration

      def client
        @client ||= BulkImports::Clients::Graphql.new(
          url: configuration.url,
          token: configuration.access_token
        )
      end
    end
  end
end
