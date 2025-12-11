# frozen_string_literal: true

module WorkItems
  module TypesFramework
    module HasType
      include ActiveRecord::FixedItemsModel::HasOne

      belongs_to_fixed_items :work_item_system_defined_type, fixed_items_class: WorkItems::SystemDefined::Type,
        foreign_key: 'work_item_type_id'

      def work_item_type
        if Feature.enabled?(:work_item_system_defined_type, group_for_feature_flag)
          work_item_system_defined_type
        else
          super
        end
      end

      def work_item_type=(type)
        if Feature.enabled?(:work_item_system_defined_type, group_for_feature_flag)
          self.work_item_system_defined_type = type
        else
          super
        end
      end

      private

      # Fetch the group from the namespace to pass it as an actor in the feature flag
      def group_for_feature_flag
        if namespace.group_namespace?
          namespace
        elsif namespace.project_namespace?
          namespace.group
        end
      end
    end
  end
end
