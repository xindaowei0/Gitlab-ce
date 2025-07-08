# frozen_string_literal: true

module Mutations
  module WorkItems
    module Hierarchy
      class AddChildrenItems < BaseMutation
        graphql_name 'WorkItemHierarchyAddChildrenItems'
        description "Updates a work item's hierarchy widget by Global ID."

        include Mutations::WorkItems::Widgetable

        authorize :read_work_item

        argument :hierarchy_widget,
          ::Types::WorkItems::Widgets::HierarchyUpdateInputType,
          required: true,
          description: 'Input for hierarchy widget.'
        argument :id,
          ::Types::GlobalIDType[::WorkItem],
          required: true,
          description: 'Global ID of the work item.'

        field :added_children, [::Types::WorkItemType],
          null: false,
          description: 'Work items that were added as children.'

        def resolve(id:, **attributes)
          Gitlab::QueryLimiting.disable!('https://gitlab.com/gitlab-org/gitlab/-/issues/408575')

          work_item = authorized_find!(id: id)

          widget_params = extract_widget_params!(work_item.work_item_type, attributes, work_item.resource_parent)
          children = widget_params.dig(:hierarchy_widget, :children)

          update_result = ::WorkItems::ParentLinks::CreateService
            .new(work_item, current_user, { issuable_references: children })
            .execute

          {
            added_children: update_result[:created_references]&.map(&:work_item) || [],
            errors: Array.wrap(update_result[:message])
          }
        end
      end
    end
  end
end
