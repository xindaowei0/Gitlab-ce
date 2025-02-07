# frozen_string_literal: true

module Types
  module WorkItems
    module Views
      module MutationParams
        class UpdateStateParamsType < BaseObject
          graphql_name 'WorkItemUpdateStateParams'

          field :state, String,
            description: 'State change'
        end
      end
    end
  end
end
