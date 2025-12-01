# frozen_string_literal: true

module WorkItems
  module SystemDefined
    class WidgetDefinition
      include ActiveRecord::FixedItemsModel::Model

      # We don't need id's here to be stable. Just remove them for easier reading.
      auto_generate_ids!

      # I took teh wording from the existing classes.
      # We can also change things and remove the duplication of `widget` if we want to.
      attribute :widget_type, :string
      attribute :widget_options, ::Gitlab::Database::Type::IndifferentJsonb.new
      attribute :work_item_type_id, :integer

      # I think we should keep a SSOT list with all possible widget types.
      # This way we can easily list them and test whether widgets for types are valid.
      WIDGET_TYPES = %i[
        assignees
        award_emoji
        color
        crm_contacts
        current_user_todos
        custom_fields
        description
        designs
        development
        email_participants
        error_tracking
        health_status
        hierarchy
        iteration
        labels
        linked_items
        linked_resources
        milestone
        notes
        notifications
        participants
        progress
        requirement_legacy
        start_and_due_date
        status
        test_reports
        time_tracking
        verification_status
        vulnerabilities
        weight
      ].freeze

      # Instead of having a huge matrix here, let's build the items based on a configuration module per type.
      # This makes things more readable and easier to maintain.
      #
      # This is the old approach where we'd define widgets separate from the type. During two paring sessions we
      # decided to move widgets symbols to the type and build widget definitions from the type configuration instead.
      ITEMS = Type::ITEMS.flat_map do |type_item|
        type_key = type_item[:name].parameterize.underscore.to_sym
        config_module = WidgetConfigurations.const_get(type_key.to_s.camelize, false)

        config_module::WIDGETS.map do |widget_type|
          {
            widget_type: widget_type,
            work_item_type_id: type_item[:id],
            widget_options: config_module::WIDGET_OPTIONS[widget_type]
          }.compact
        end
      end.freeze

      # This is how we could roughly build the items based on widgets defined on the type.
      # I stopped here because Stefanos is already taking this to the implementation phase.
      #
      # ITEMS = Type.all.flat_map do |type_item|
      #   type_item.widgets.map do |widget|
      #     {
      #       widget_type: widget_type,
      #       work_item_type_id: type_item[:id],
      #       widget_options: config_module::WIDGET_OPTIONS[widget_type]
      #     }.compact
      #   end
      # end

      # This is the old behavior. Maybe we can do better? Not sure.
      def self.available_widgets
        WIDGET_TYPES.filter_map do |type|
          new(widget_type: type).widget_class
        end
      end

      def work_item_type
        WorkItems::SystemDefined::Type.find(work_item_type_id)
      end

      def widget_class
        return unless widget_type

        WorkItems::Widgets.const_get(widget_type.camelize, false)
      rescue NameError
        nil
      end

      def build_widget(work_item)
        widget_class.new(work_item, widget_definition: self)
      end
    end
  end
end
