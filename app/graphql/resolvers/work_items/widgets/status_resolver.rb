# frozen_string_literal: true

module Resolvers
  module WorkItems
    module Widgets
      class StatusResolver < BaseResolver
        type ::Types::WorkItems::Widgets::StatusType.connection_type, null: true

        def resolve
          # Implement during https://gitlab.com/gitlab-org/gitlab/-/issues/498393
          [::WorkItems::Widgets::Status.new(nil), ::WorkItems::Widgets::Status.new(nil)]
        end
      end
    end
  end
end
