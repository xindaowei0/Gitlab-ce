# frozen_string_literal: true

module WorkItems
  class FixedDatesLogic
    def initialize(dates_source, can_rollup:)
      @dates_source = dates_source
      @can_rollup = can_rollup
    end

    def fixed?
      return true unless @can_rollup
      return true if dates_source.start_date_is_fixed && dates_source.start_date_fixed.present?
      return true if dates_source.due_date_is_fixed && dates_source.due_date_fixed.present?
      return true if dates_source.start_date_is_fixed && dates_source.due_date_is_fixed

      false
    end

    def start_date
      return dates_source.start_date_fixed if fixed?

      dates_source.start_date
    end

    def start_date_fixed
      dates_source.start_date_fixed
    end

    def start_date_sourcing_work_item
      return if fixed?

      dates_source.start_date_sourcing_work_item
    end

    def start_date_sourcing_milestone
      return if fixed?

      dates_source.start_date_sourcing_milestone
    end

    def due_date
      return dates_source.due_date_fixed if fixed?

      dates_source.due_date
    end

    def due_date_fixed
      dates_source.due_date_fixed
    end

    def due_date_sourcing_work_item
      return if fixed?

      dates_source.due_date_sourcing_work_item
    end

    def due_date_sourcing_milestone
      return if fixed?

      dates_source.due_date_sourcing_milestone
    end

    private

    attr_reader :dates_source
  end
end
