# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class InlineViewComponent < TextViewComponent
        def self.view_name
          'text_inline'
        end

        def lines
          @diff_file.highlighted_diff_lines
        end

        def get_line_side(line)
          line
        end

        def range_view_component
          InlineLineRangeComponent
        end
      end
    end
  end
end
