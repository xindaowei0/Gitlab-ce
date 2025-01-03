# frozen_string_literal: true

module Features
  module IterationHelpers
    def iteration_period(iteration)
      "#{iteration.start_date.to_fs(:medium)} - #{iteration.due_date.to_fs(:medium)}"
    end

    def iteration_period_display_no_year(iteration)
      "#{iteration.start_date.strftime('%b %-d')} - #{iteration.due_date.strftime('%b %-d')}"
    end

    def iteration_period_display(iteration)
      if iteration.start_date.year == iteration.due_date.year
        "#{iteration.start_date.strftime('%b %-d')} - #{iteration.due_date.strftime('%b %-d, %Y')}"
      else
        "#{iteration.start_date.strftime('%b %-d, %Y')} - #{iteration.due_date.strftime('%b %-d, %Y')}"
      end
    end

    def iteration_period_display_with_no_year_difference(iteration)
      "#{iteration.start_date.strftime('%b %-d')} - #{iteration.due_date.strftime('%b %-d, %Y')}"
    end
  end
end
