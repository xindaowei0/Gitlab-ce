# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class ParallelLineRangeComponent < TextLineRangeComponent
        def line_count_between
          return -1 unless @line_range[:prev] && @line_range[:lines][1]

          first_pair = @line_range[:lines].first
          first_line = first_pair[:left] || first_pair[:right]
          prev_pair = @line_range[:prev][:lines].last
          prev_line = prev_pair[:left] || prev_pair[:right]
          first_line.old_pos - prev_line.old_pos
        end
      end
    end
  end
end
