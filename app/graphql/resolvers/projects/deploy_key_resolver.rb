# frozen_string_literal: true

module Resolvers
  module Projects
    class DeployKeyResolver < BaseResolver
      type Types::AccessLevels::DeployKeyType, null: true

      def resolve(title_query: nil)
        Autocomplete::DeployKeysWithWriteAccessFinder.new(current_user, object).execute(title_search_term: title_query)
      end
    end
  end
end
