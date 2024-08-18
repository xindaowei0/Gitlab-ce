# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class ParallelViewComponent < TextViewComponent
        def self.view_name
          'text_parallel'
        end

        def lines
          @diff_file.parallel_diff_lines
        end

        def get_line_side(line)
          line[:left] || line[:right]
        end

        def range_view_component
          ParallelLineRangeComponent
        end
      end
    end
  end
end
