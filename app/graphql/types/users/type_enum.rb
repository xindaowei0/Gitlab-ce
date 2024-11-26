# frozen_string_literal: true

module Types
  module Users
    class TypeEnum < BaseEnum
      graphql_name 'UserType'
      description 'Possible types of a user'

      User.user_types.each do |key, value|
        value key.upcase, value: value, description: "A #{key.humanize.downcase} user type"
      end
    end
  end
end
