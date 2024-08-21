# frozen_string_literal: true

module WorkItems
  module WidgetableService
    # rubocop:disable Gitlab/ModuleWithInstanceVariables
    def initialize_callbacks!(work_item)
      @callbacks = work_item.widgets.filter_map do |widget|
        callback_class = widget.class.try(:callback_class)

        next if callback_class.nil?

        callback_params = @widget_params[widget.class.api_symbol] || {}
        callback_params[:excluded_in_new_type] = true if new_type_excludes_widget?(widget, work_item.resource_parent)

        if callback_class.const_defined?(:ALLOWED_PARAMS)
          callback_params.reverse_merge!(params.slice(*callback_class::ALLOWED_PARAMS))
        end

        next if callback_params.blank?

        callback_class.new(issuable: work_item, current_user: current_user, params: callback_params)
      end

      remove_callback_params
      @callbacks.each(&:after_initialize)
    end
    # rubocop:enable Gitlab/ModuleWithInstanceVariables

    def handle_quick_actions(work_item)
      # Do not handle quick actions unless the work item is the default Issue.
      super if work_item.work_item_type == WorkItems::Type.default_by_type(:issue)

      # For other types, quick actions depend on the available widgets for the type
      handle_widget_quick_actions!(work_item)
    end

    private

    def new_type_excludes_widget?(widget, resource_parent)
      return false unless params[:work_item_type]

      params[:work_item_type].widget_classes(resource_parent).exclude?(widget.class)
    end

    def handle_widget_quick_actions!(work_item)
      return unless work_item.has_widget?(:description)

      widget_description_param = widget_params[::WorkItems::Widgets::Description.api_symbol]
      return unless widget_description_param

      merge_quick_actions_into_params!(work_item, params: widget_description_param)

      # cleanup `description` param so that it is not passed into common params after transform_quick_action_params
      quick_action_params = widget_description_param.dup
      quick_action_params.delete(:description)

      parsed_params = work_item.transform_quick_action_params(quick_action_params)

      widget_params.merge!(parsed_params[:widgets])
      params.merge!(parsed_params[:common])
    end
  end
end
