# frozen_string_literal: true

module Types
  module Ci
    class RunnerRegistrationTypeEnum < BaseEnum
      graphql_name 'CiRunnerRegistrationType'

      ::Ci::Runner.registration_types.each_key do |type|
        value type.upcase,
          description: "A runner that was created by #{type.tr('_', ' ')}.",
          value: type
      end
    end
  end
end
