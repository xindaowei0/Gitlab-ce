# frozen_string_literal: true

module Mutations
  module WorkItems
    module Hierarchy
      class Reorder < BaseMutation
        graphql_name 'workItemsHierarchyReorder'
        description 'Reorder a work item in the children tree.'

        argument :id, ::Types::GlobalIDType[::WorkItem],
          required: true, description: 'Global ID of the work item to be reordered.'

        argument :adjacent_work_item_id,
          ::Types::GlobalIDType[::WorkItem],
          required: false,
          loads: ::Types::WorkItemType,
          description: 'ID of the work item to be switched with.'

        argument :parent_id, ::Types::GlobalIDType[::WorkItem],
          required: false,
          loads: ::Types::WorkItemType,
          description: 'Global ID of the new parent work item.'

        argument :relative_position,
          Types::RelativePositionTypeEnum,
          required: false,
          description: 'Type of switch. Valid values are `BEFORE` or `AFTER`.'

        field :work_item, Types::WorkItemType,
          null: true, description: 'Work item after mutation.'

        field :adjacent_work_item, Types::WorkItemType,
          null: true, description: 'Adjacent work item after mutation.'

        field :parent_work_item, Types::WorkItemType,
          null: true, description: "Work item's parent after mutation."

        authorize :read_work_item

        def ready?(**args)
          validate_position_args!(args)

          @work_item = authorized_find!(id: args.delete(:id))
          @relative_position = args.delete(:relative_position)
          @adjacent_work_item = authorized_find!(id: args.delete(:adjacent_work_item))
          new_parent = authorized_find!(id: args.delete(:parent)) if args[:parent]
          @work_item_parent = new_parent || work_item.work_item_parent

          validate_parent!

          super
        end

        def resolve(_args)
          service_response = reorder_work_item

          {
            work_item: work_item,
            adjacent_work_item: adjacent_work_item,
            parent_work_item: work_item_parent,
            errors: service_response[:status] == :error ? Array.wrap(service_response[:message]) : []
          }
        end

        private

        attr_reader :work_item, :work_item_parent, :adjacent_work_item, :relative_position

        def find_object(id:)
          GitlabSchema.object_from_id(id, expected_type: ::WorkItem).sync
        end

        def reorder_work_item
          arguments = {
            target_issuable: work_item,
            adjacent_work_item: adjacent_work_item,
            relative_position: relative_position
          }

          ::WorkItems::ParentLinks::ReorderService.new(work_item_parent, current_user, arguments).execute
        end

        def validate_parent!
          return unless adjacent_work_item

          return unless work_item_parent != adjacent_work_item.work_item_parent

          raise Gitlab::Graphql::Errors::ArgumentError,
            _("The adjacent work item's parent must match the moving work item's parent.")
        end

        def validate_position_args!(args)
          return unless args.slice(:adjacent_work_item, :relative_position).one?

          raise Gitlab::Graphql::Errors::ArgumentError,
            _('Both adjacentWorkItemId and relativePosition are required.')
        end
      end
    end
  end
end
