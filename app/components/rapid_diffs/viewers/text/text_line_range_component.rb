# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class TextLineRangeComponent < ViewComponent::Base
        include ::Gitlab::Utils::StrongMemoize

        MAX_EXPANDABLE_LINES = 20

        def initialize(line_range:, diff_file:)
          @line_range = line_range
          @diff_file = diff_file
        end

        def line_count_between
          # Line structure differs between inline and parallel views
          # This should be implemented by a concrete line range viewer
          raise NotImplementedError
        end

        def small_line_count
          line_count_between >= MAX_EXPANDABLE_LINES || line_count_between == -1
        end

        def show_expand_down
          (!@line_range[:next] || @line_range[:prev]) && small_line_count
        end

        def show_expand_up
          @line_range[:next] && small_line_count
        end

        def show_expand_both
          line_count_between != -1 && line_count_between < MAX_EXPANDABLE_LINES
        end

        def line_content(line)
          if line.blank?
            "&nbsp;".html_safe
          elsif line.start_with?('+', '-', ' ')
            # `sub` and substring-ing would destroy HTML-safeness of `line`
            line[1, line.length]
          else
            line
          end
        end

        def line_text(line)
          return unless line

          line.rich_text ? line_content(line.rich_text) : line.text
        end

        def line_link(line, position)
          return unless line

          line_number = position == :new ? line.new_pos : line.old_pos
          id = @diff_file.line_side_code(line, position)
          link = link_to line_number, "##{id}", { data: { line_number: line_number } }
          [link, id]
        end

        def legacy_id(line)
          return unless line

          @diff_file.line_code(line)
        end

        def expand_buttons
          buttons = ''
          buttons += render ExpandLinesComponent.new(direction: :down) if show_expand_down
          buttons += render ExpandLinesComponent.new(direction: :up)   if show_expand_up
          buttons += render ExpandLinesComponent.new(direction: :both) if show_expand_both
          buttons
        end
        strong_memoize_attr :expand_buttons
      end
    end
  end
end
