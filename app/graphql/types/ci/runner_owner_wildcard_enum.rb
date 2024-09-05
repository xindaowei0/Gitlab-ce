# frozen_string_literal: true

module Types
  module Ci
    class RunnerOwnerWildcardEnum < BaseEnum
      graphql_name 'CiRunnerOwnerWildcard'

      value 'ADMINISTRATOR',
        description: "Filter runners owned by an administrator.",
        value: :administrator

      value 'NONE',
        description: "Filter runners that are not owned.",
        value: :none
    end
  end
end
