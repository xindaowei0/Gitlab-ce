# frozen_string_literal: true

module Types
  module WorkItems
    module WidgetInterface
      include Types::BaseInterface

      graphql_name 'WorkItemWidget'

      field :type,
        ::Types::WorkItems::WidgetTypeEnum,
        null: true,
        description: 'Widget type.'

      # Whenever a new widget is added make sure to update the spec to avoid N + 1 queries in
      # spec/requests/api/graphql/project/work_items_spec.rb and add the necessary preloads
      # in app/graphql/resolvers/work_items_resolver.rb

      def self.get_classes_in_module(mod)
        mod.constants.flat_map do |const_name|
          const = mod.const_get(const_name, false)
          if const.is_a?(Class)
            const
          elsif const.is_a?(Module)
            get_classes_in_module(const)
          end
        end.compact
      end

      def self.all_widget_types
        get_classes_in_module(::Types::WorkItems::Widgets).reject { |klass| klass.to_s.end_with?('InputType') }
      end

      def self.resolve_type(object, context)
        widget_type_mapping = all_widget_types.index_by { |type| type.to_s.demodulize.gsub('Type', '') }
        widget_class_name = object.class.name.demodulize
        graphql_type = widget_type_mapping[widget_class_name]
        raise "Unknown GraphQL type for widget #{object}" if graphql_type.nil?

        graphql_type
      end

      orphan_types(*all_widget_types)
    end
  end
end
