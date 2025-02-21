# frozen_string_literal: true

module Resolvers
  module WorkItems
    module Widgets
      class CustomStatusResolver < BaseResolver
        type ::Types::WorkItems::Widgets::CustomStatusType.connection_type, null: true

        def resolve
          # Today the work item type doesn't contain the namespace_id and it won't include
          # the namespace ID if it uses default work item types.
          # So we'd need to pass the namespace_id down to the resolver.
          # Maybe using context etc.
          lifecycle_for(object.work_item_type).statuses
        end

        private

        def lifecycle_for(work_item_type)
          base_type = work_item_type.base_type.to_sym
          ::WorkItems::Statuses::SystemDefined::Lifecycle.of_work_item_type_base_type(base_type)

          # TODO: Implement switch that picks system defined or custom lifecycle based on namespace
          # if namespace.present? && namespace.status_enabled?
          #   ::WorkItems::CustomStatus::Lifecycle.find_by(namespace: namespace: work_item_type: work_item_type)
          # else
          #   base_type = work_item_type.base_type.to_sym
          #   ::WorkItems::SystemDefined::Lifecycle.of_work_item_type_base_type(base_type)
          # end
        end
      end
    end
  end
end
