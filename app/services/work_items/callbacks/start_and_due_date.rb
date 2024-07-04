# frozen_string_literal: true

module WorkItems
  module Callbacks
    class StartAndDueDate < Base
      def before_create
        set_dates
      end

      def before_update
        set_dates
      end

      private

      def set_dates
        return unless update_start_and_due_date?

        dates_source.assign_attributes(dates_source_params)
      end

      def dates_source
        @dates_source ||= work_item.dates_source || work_item.build_dates_source
      end

      def update_start_and_due_date?
        params.present? && has_permission?(:set_work_item_metadata)
      end

      def dates_source_params
        return { start_date: nil, due_date: nil } if excluded_in_new_type?
        return {} if params.values_at(:start_date, :due_date).empty?

        if params.has_key?(:start_date)
          params[:start_date_fixed] = params[:start_date]
          params[:start_date_is_fixed] = true
        end

        if params.has_key?(:due_date)
          params[:due_date_fixed] = params[:due_date]
          params[:due_date_is_fixed] = true
        end

        params
      end
    end
  end
end
