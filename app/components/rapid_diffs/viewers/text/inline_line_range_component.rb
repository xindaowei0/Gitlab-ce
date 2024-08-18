# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class InlineLineRangeComponent < TextLineRangeComponent
        def line_count_between
          return -1 unless @line_range[:prev] && @line_range[:lines][1]

          @line_range[:lines].first.old_pos - @line_range[:prev][:lines].last.old_pos
        end
      end
    end
  end
end
