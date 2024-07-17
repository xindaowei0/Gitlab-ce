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
      ORPHAN_TYPES = [
        ::Types::WorkItems::Widgets::DescriptionType,
        ::Types::WorkItems::Widgets::HierarchyType,
        ::Types::WorkItems::Widgets::LabelsType,
        ::Types::WorkItems::Widgets::AssigneesType,
        ::Types::WorkItems::Widgets::StartAndDueDateType,
        ::Types::WorkItems::Widgets::MilestoneType,
        ::Types::WorkItems::Widgets::NotesType,
        ::Types::WorkItems::Widgets::NotificationsType,
        ::Types::WorkItems::Widgets::CurrentUserTodosType,
        ::Types::WorkItems::Widgets::AwardEmojiType,
        ::Types::WorkItems::Widgets::LinkedItemsType,
        ::Types::WorkItems::Widgets::ParticipantsType,
        ::Types::WorkItems::Widgets::TimeTracking::TimeTrackingType,
        ::Types::WorkItems::Widgets::DesignsType,
        ::Types::WorkItems::Widgets::DevelopmentType
      ].freeze

      def self.all_orphan_types
        ORPHAN_TYPES
      end

      def self.resolve_type(object, context)
        widget_type_mapping = all_orphan_types.index_by { |type| type.to_s.demodulize.gsub('Type', '') }
        widget_class_name = object.class.name.demodulize
        graphql_type = widget_type_mapping[widget_class_name]
        raise "Unknown GraphQL type for widget #{object}" if graphql_type.nil?

        graphql_type
      end

      orphan_types(*all_orphan_types)
    end
  end
end

Types::WorkItems::WidgetInterface.prepend_mod
