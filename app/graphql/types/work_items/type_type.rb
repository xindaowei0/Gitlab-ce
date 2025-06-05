# frozen_string_literal: true

module Types
  module WorkItems
    class TypeType < BaseObject
      graphql_name 'WorkItemType'

      authorize :read_work_item_type

      field :icon_name, GraphQL::Types::String,
        null: true,
        description: 'Icon name of the work item type.'
      field :id, ::Types::GlobalIDType[::WorkItems::Type],
        null: false,
        description: 'Global ID of the work item type.'
      field :name, GraphQL::Types::String,
        null: false,
        description: 'Name of the work item type.'
      field :widget_definitions, [::Types::WorkItems::WidgetDefinitionInterface],
        null: true,
        description: 'Available widgets for the work item type.',
        method: :widgets,
        experiment: { milestone: '16.7' }

      field :supported_conversion_types, [::Types::WorkItems::TypeType],
        null: true,
        description: 'Supported conversion types for the work item type.',
        experiment: { milestone: '17.8' }

      field :widgets_lost_on_conversion, [::Types::WorkItems::WidgetDefinitionInterface],
        null: true,
        description: 'Widgets that will be lost when converting from source work item type to target work item type.' do
          argument :source, ::Types::GlobalIDType[::WorkItems::Type],
            required: true,
            description: 'Source work item type to convert from.'
          argument :target, ::Types::GlobalIDType[::WorkItems::Type],
            required: true,
            description: 'Target work item type to convert to.'
        end

      def widget_definitions
        object.widgets(context[:resource_parent])
      end

      def supported_conversion_types
        object.supported_conversion_types(context[:resource_parent], current_user)
      end

      def widgets_lost_on_conversion(source:, target:)
        source_type = GitlabSchema.find_by_gid(source)
        target_type = GitlabSchema.find_by_gid(target)

        return [] unless source_type && target_type

        # Handle BatchLoader objects
        source_type = source_type.sync if source_type.respond_to?(:sync)
        target_type = target_type.sync if target_type.respond_to?(:sync)

        return [] unless source_type && target_type

        source_widgets = source_type.widgets(context[:resource_parent])
        target_widgets = target_type.widgets(context[:resource_parent])
        target_widget_types = target_widgets.map(&:widget_type).to_set
        source_widgets.reject { |widget| target_widget_types.include?(widget.widget_type) }
      end
    end
  end
end
