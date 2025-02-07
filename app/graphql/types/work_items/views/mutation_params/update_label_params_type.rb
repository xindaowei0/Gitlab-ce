# frozen_string_literal: true

module Types
  module WorkItems
    module Views
      module MutationParams
        class UpdateLabelParamsType < BaseObject
          graphql_name 'WorkItemUpdateLabelParams'

          field :add_label_ids, [::Types::GlobalIDType[::Label]],
            description: 'Global IDs of labels to be added to the work item.'

          field :remove_label_ids, [::Types::GlobalIDType[::Label]],
            description: 'Global IDs of labels to be remove from the work item.'
        end
      end
    end
  end
end
