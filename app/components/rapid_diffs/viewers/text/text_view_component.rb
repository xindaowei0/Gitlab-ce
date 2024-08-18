# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class TextViewComponent < ViewerComponent
        def lines
          raise NotImplementedError
        end

        def get_line_side(line)
          raise NotImplementedError
        end

        def range_view_component
          raise NotImplementedError
        end

        def line_range_view(line_range)
          range_view_component.new(
            line_range: line_range,
            diff_file: @diff_file
          )
        end

        def line_ranges
          # TODO: suggest switching whitespace mode when there are zero changes
          return [] if lines.empty?

          ranges = []
          current = nil
          lines.each do |line|
            line_side = get_line_side(line)
            is_match = line_side.type == 'match'
            if is_match || !current
              lines = is_match ? [] : [line]
              line_range = { match: (line_side if is_match), lines: lines, prev: ranges.last }
              current[:next] = line_range if current
              current = line_range
              ranges.push(current)
            else
              current[:lines].push(line)
            end
          end

          last_line = lines.last
          line_side = get_line_side(last_line)
          if !@diff_file.deleted_file? && line_side && line_side.new_pos < @diff_file.blob.lines.size
            ranges.push({ match: line_side, lines: [], prev: current, last: true })
          end

          ranges
        end
      end
    end
  end
end
