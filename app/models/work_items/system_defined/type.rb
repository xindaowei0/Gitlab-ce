# frozen_string_literal: true

module WorkItems
  module SystemDefined
    class Type
      include ActiveRecord::FixedItemsModel::Model
      include GlobalID::Identification
      include Gitlab::Utils::StrongMemoize
      include WorkItems::TypeInterface

      # We can calculate that from the name
      # attribute :key, :symbol
      attribute :name, :string
      # This is how we could work with configuration/setting per type that we'll then expose in the API
      # to perform checks.
      # Obviously this this attribute is a bad example, but it shows the idea.
      # TODO: Maybe just move items to EE override? Because we now store in code we don't need types of EE in CE code?
      attribute :ee_only, :boolean, default: false
      # We can calculate that from the name. But maybe we want to move that to an icon enum later?
      # Because icons can change and that way we'd only need to change the definition and not the data.
      # We'll also want to use an enum for custom type icons.
      # attribute :icon_name, :string
      attribute :use_legacy_view, :boolean, default: false

      # get all classes of a given names
      # iterate through the constants and fetch the hash of the configuration method
      # build the items array of that....

      # more modules in the namespace

      # def fixed_items
      #   [
      #     WorkItems::SystemDefined::TypeConfigurations::Issue.configuration,
      #     WorkItems::SystemDefined::Incident.configuration,
      #     WorkItems::SystemDefined::TestCase.configuration,
      #     WorkItems::SystemDefined::Requirement.configuration,
      #     WorkItems::SystemDefined::Task.configuration,
      #     WorkItems::SystemDefined::Objective.configuration,
      #   ]
      # end

      ITEMS = [
        # WorkItems::SystemDefined::TypeConfigurations::Issue.configuration,
        # WorkItems::SystemDefined::Incident.configuration,
        # WorkItems::SystemDefined::TestCase.configuration,
        # WorkItems::SystemDefined::Requirement.configuration,
        # WorkItems::SystemDefined::Task.configuration,
        # WorkItems::SystemDefined::Objective.configuration,
        {
          id: 1,
          name: 'Issue',
        },
        {
          id: 2,
          name: 'Incident',
          use_legacy_view: true
        },
        {
          id: 3,
          name: 'Test Case',
          ee_only: true
        },
        {
          id: 4,
          name: 'Requirement',
          ee_only: true
        },
        {
          id: 5,
          name: 'Task'
        },
        {
          id: 6,
          name: 'Objective',
          ee_only: true
        },
        {
          id: 7,
          name: 'Key Result',
          ee_only: true
        },
        {
          id: 8,
          name: 'Epic',
          ee_only: true
        },
        {
          id: 9,
          name: 'Ticket'
        }
      ].freeze

      class << self
        # Could be an idea to fetch the "base type" to reduce the length of the expression.
        # WorkItems::SystemDefined::Type[:issue] vs. WorkItems::SystemDefined::Type.by_base_type(:issue)
        def [](key)
          return if key.nil?

          # Accept several input formats
          key = key.parameterize.underscore.to_sym unless key.is_a?(Symbol)

          all.find { |item| item.key == key }
        end

        # Instead of default_issue_type? Because we said everything will fall back to issue?
        def default
          self[:issue]
        end

        # Scopes are not ideal right now because we cannot chain them (scope.order...).
        # I'm unsure whether we should introduce an intermediate class that handles queries better.
        # For now, let's just add class methods that do what we need.
        # scope :order_by_name_asc, -> { order(arel_table[:name].lower.asc) }
        def by_ids_ordered_by_name(ids)
          where(id: ids).sort_by { |type| type.name.downcase }
        end

        # scope :by_type, ->(base_type) { where(base_type: base_type) }
        def by_keys_ordered_by_name(keys)
          # TODO: Also allow methods that exist in where/find_by
          all.select { |item| keys.include?(item.key) }.sort_by { |type| type.name.downcase }
        end

        # def by_keys(keys)
        #   all.select { |item| keys.include?(item.key) }
        # end

        def ordered_by_name
          all.sort_by { |type| type.name.downcase }
        end

        def allowed_group_level_types(resource_parent)
          return [:epic] if resource_parent.licensed_feature_available?(:epics)

          []
        end
      end

      def key
        name.parameterize.underscore.to_sym
      end

      def icon_name
        "issue-type-#{parameterized_name}"
      end

      # USe legacy format
      def to_global_id(_options = {})
        ::Gitlab::GlobalId.build(self, model_name: 'WorkItems::Type', id: id)
      end
      alias_method :to_gid, :to_global_id
      # WorkItems::Type/1 issue - > SD type
      # WorkItems::Type/1 feature - > custom type
      # WorkItems::Custom::Type/18729487 pizza - > custom type


      def widget_definitions
        WorkItems::SystemDefined::WidgetDefinition.where(work_item_type_id: id)
      end
      # memoize by id maybe
      # strong_memoize_attr :widget_definitions

      # We don't need "enabled_widgets" any more because there's no point in disabling them for system defined ones.
      def widgets(_resource_parent)
        widget_definitions.filter(&:widget_class)
      end

      def widget_classes(resource_parent)
        widgets(resource_parent).map(&:widget_class)
      end

      # We could use a simply JSON based approach for now where capabilities are defined.
      # But we need a place where we define required widgets for the capability.
      # Usage would be something like this:
      # work_item_type.capable_of?(:service_desk)
      # work_item_type.capable_of?(:incident_management)
      def capable_of?(capability)
        false
      end

      # Defines behavior using a flag based style. This should help us to replace all hard coded checks
      # with configuration checks.
      def configured_for?(configuration)
        !!try(configuration)
      end

      # The following methods are copied over from WorkItems::Type and adjusted.
      # Not sure how much of it we really need, so let's keep them here for now.

      # TODO: Move to something generic like .supports_widget?(widget_type)
      def supports_assignee?(resource_parent)
        widget_classes(resource_parent).include?(::WorkItems::Widgets::Assignees)
      end

      def supports_time_tracking?(resource_parent)
        widget_classes(resource_parent).include?(::WorkItems::Widgets::TimeTracking)
      end

      # I didn't care about EE and CC differences for now.... but we'd want to have CE and EE classes for sure.
      # TODO: move to EE
      def status_lifecycle_for(namespace_id)
        custom_lifecycle_for(namespace_id) || system_defined_lifecycle
      end

      # TODO: move to EE
      def custom_status_enabled_for?(namespace_id)
        return false unless namespace_id

        ::WorkItems::TypeCustomLifecycle.exists?(
          work_item_type_id: id,
          namespace_id: namespace_id
        )
      end

      # TODO: move to EE
      def custom_lifecycle_for(namespace_id)
        return unless namespace_id

        ::WorkItems::Statuses::Custom::Lifecycle
          .includes(:statuses, :default_open_status, :default_closed_status, :default_duplicate_status)
          .joins(:type_custom_lifecycles)
          .find_by(
            namespace_id: namespace_id,
            type_custom_lifecycles: { work_item_type_id: id, namespace_id: namespace_id }
          )
      end

      # TODO: move to EE
      def system_defined_lifecycle
        ::WorkItems::Statuses::SystemDefined::Lifecycle.of_work_item_base_type(key)
      end

      # TODO:
      # has_many :user_preferences,
      #   class_name: 'WorkItems::UserPreference',
      #   inverse_of: :work_item_type

      def allowed_child_types_by_name
        child_type_ids = WorkItems::SystemDefined::HierarchyRestriction
          .where(parent_type_id: id)
          .map(&:child_type_id)

        self.class.by_ids_ordered_by_name(child_type_ids)
      end

      def allowed_parent_types_by_name
        parent_type_ids = WorkItems::SystemDefined::HierarchyRestriction
          .where(child_type_id: id)
          .map(&:parent_type_id)
        self.class.by_ids_ordered_by_name(parent_type_ids)
      end

      def descendant_types
        descendant_types = []
        next_level_child_types = allowed_child_types

        loop do
          descendant_types += next_level_child_types

          # We remove types that we've already seen to avoid circular dependencies
          next_level_child_types = next_level_child_types.flat_map(&:allowed_child_types) - descendant_types

          break if next_level_child_types.empty?
        end

        descendant_types
      end
      strong_memoize_attr :descendant_types

      def supported_conversion_types(resource_parent, user)
        type_names = supported_conversion_base_types(resource_parent, user) - [key]
        self.class.by_keys_ordered_by_name(type_names)
      end

      def unavailable_widgets_on_conversion(target_type, resource_parent)
        source_widgets = widgets(resource_parent)
        target_widgets = target_type.widgets(resource_parent)
        target_widget_types = target_widgets.map(&:widget_type).to_set
        source_widgets.reject { |widget| target_widget_types.include?(widget.widget_type) }
      end

      def allowed_child_types(authorize: false, resource_parent: nil)
        types = allowed_child_types_by_name

        return types unless authorize

        authorized_types(types, resource_parent, :child)
      end

      def allowed_parent_types(authorize: false, resource_parent: nil)
        types = allowed_parent_types_by_name

        return types unless authorize

        authorized_types(types, resource_parent, :parent)
      end

      private

      def parameterized_name
        name.parameterize
      end

      def supported_conversion_base_types(_resource_parent, _user)
        self.class.where(ee_only: false).map(&:key)
      end

      # overridden in EE to check for EE-specific restrictions
      def authorized_types(types, _resource_parent, _relation)
        types
      end
    end
  end
end
