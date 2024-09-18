# frozen_string_literal: true

module WorkItems
  module DataSync
    class BaseCreateService < ::WorkItems::CreateService
      attr_reader :original_work_item, :sync_data_mapping

      # rubocop:disable Layout/LineLength -- Keyword arguments are making the line a bit longer
      def initialize(original_work_item, container:, perform_spam_check: false, current_user: nil, params: {})
        super(
          container: container,
          perform_spam_check: perform_spam_check,
          current_user: current_user,
          params: params,
          widget_params: {}
        )

        @original_work_item = original_work_item
      end
      # rubocop:enable Layout/LineLength

      def initialize_callbacks!(work_item)
        @callbacks = work_item.widgets.filter_map do |widget|
          callback_class = widget.class.sync_data_callback_class
          next if callback_class.nil?

          callback_class.new(
            work_item: @original_work_item,
            target_work_item: work_item,
            widget: widget,
            current_user: current_user,
            params: {}
          )
        end
      end
    end
  end
end
