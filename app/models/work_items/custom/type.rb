# frozen_string_literal: true

module WorkItems
  module Custom
    class Type < ApplicationRecord
      include WorkItems::TypeInterface
      # include CacheMarkdownField

      self.table_name = 'work_item_custom_types'

      # cache_markdown_field :description, pipeline: :single_line

      belongs_to :organization, optional: true
      belongs_to :namespace, optional: true

      enum :icon_name, {
        work_item_enhancement: 0,
        work_item_epic: 1,
        work_item_feature_flag: 2,
        work_item_feature: 3,
        work_item_incident: 4,
        work_item_issue: 5,
        work_item_keyresult: 6,
        work_item_maintenance: 7,
        work_item_objective: 8,
        work_item_requirement: 9,
        work_item_task: 10,
        work_item_test_case: 11,
        work_item_ticket: 12,
        bug: 13
      }

      validates :name, presence: true
      validates :name, length: { maximum: 255 }
      validates :plural_name, length: { maximum: 255 }
      # validates :description, length: { maximum: 1024 }
      validates :name, uniqueness: { scope: :organization_id }, if: :organization_id?
      validates :name, uniqueness: { scope: :namespace_id }, if: :namespace_id?
      validates :icon_name, presence: true

      validate :single_parent_set

      scope :for_organization, ->(organization) { where(organization_id: organization.id) }
      scope :for_namespace, ->(namespace) { where(namespace_id: namespace.id) }
      scope :order_by_name_asc, -> { order(arel_table[:name].lower.asc) }

      # Until we don't have widget customization etc. we can simply delegate to teh system defined type
      delegate :supported_conversion_types, :widgets, :widget_classes, :allowed_child_types, :allowed_parent_types, :descendant_types,
        to: :base_type

      def to_global_id(_options = {})
        if converted_from_system_defined_type_identifier.present?
          ::Gitlab::GlobalId.build(self, model_name: 'WorkItems::Type', id: converted_from_system_defined_type_identifier)
        else
          ::Gitlab::GlobalId.build(self, model_name: 'WorkItems::Custom::Type', id: id)
        end
      end
      alias_method :to_gid,

      def parent
        organization || namespace
      end

      def key
        return converted_from_system_defined_type.key if converted_from_system_defined_type_identifier.present?

        name.parameterize.underscore.to_sym
      end

      # TODO: We need some sort of base type a custom type is based on. So for real custom types it's "issue" and
      def base_type
        return converted_from_system_defined_type if converted_from_system_defined_type_identifier.present?

        # TODO: Maybe create widget definition records TODAY for custom types instead of delegating it?
        # Concern: what about adding a new widget in the meantime? Data migration?
        # its fine delegating to the system defined type for now.
        WorkItems::SystemDefined::Type[:issue]
      end

      def converted_from_system_defined_type
        return unless converted_from_system_defined_type_identifier

        WorkItems::SystemDefined::Type.find(converted_from_system_defined_type_identifier)
      end

      def icon_name_with_prefix
        icon_name.tr('_', '-').to_s
      end

      private

      def single_parent_set
        parent_count = [organization_id, namespace_id].compact.size

        if parent_count == 0
          errors.add(:base, 'must belong to either an organization or namespace')
        elsif parent_count > 1
          errors.add(:base, 'cannot belong to both organization and namespace')
        end
      end
    end
  end
end
