# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      class CrmContactsInputType < BaseInputObject
        graphql_name 'WorkItemWidgetCrmContactsInput'

        argument :contact_ids,
          [::Types::GlobalIDType[::CustomerRelations::Contact]],
          required: true,
          description: 'CRM contact IDs to set. Replaces existing contacts by default.'

        argument :operation_mode,
          Types::MutationOperationModeEnum,
          required: false,
          description: 'Changes the operation mode. Defaults to REPLACE.'
      end
    end
  end
end
