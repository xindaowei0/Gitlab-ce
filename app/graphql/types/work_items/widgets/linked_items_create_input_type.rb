# frozen_string_literal: true

module Types
  module WorkItems
    module Widgets
      class LinkedItemsCreateInputType < BaseInputObject
        graphql_name 'WorkItemWidgetLinkedItemsCreateInput'

        MAX_WORK_ITEMS = 10

        argument :link_type, ::Types::WorkItems::RelatedLinkTypeEnum,
          required: false, description: 'Type of link. Defaults to `RELATED`.'
        argument :work_items_ids, [::Types::GlobalIDType[::WorkItem]],
          required: true,
          prepare: ->(ids, _ctx) { ids.map { |gid| gid.model_id.to_i } },
          description: "Global IDs of the items to link. Maximum number of IDs you can provide: #{MAX_WORK_ITEMS}."
      end
    end
  end
end
