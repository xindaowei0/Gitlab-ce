# frozen_string_literal: true

module Gitlab
  module Diff
    class Suggestion
      def initialize(text, line:, above:, below:, diff_file:)
        @text = text
        @line = line
        @above = above.to_i
        @below = below.to_i
        @diff_file = diff_file
      end

      def diff_lines
        diff.diff_lines
      end

      def to_hash
        {
          from_content: from_content,
          to_content: to_content,
          lines_above: @above,
          lines_below: @below
        }
      end

      def from_content
        ::Suggestion.from_content(@diff_file, from_line, to_line)
      end

      def to_content
        # The parsed suggestion doesn't have information about the correct
        # ending characters (we may have a line break, or not), so we take
        # this information from the last line being changed (last
        # characters).
        endline_chars = line_break_chars(from_content.lines.last)
        "#{@text}#{endline_chars}"
      end

      def from_line
        ::Suggestion.calculate_from_line(@line, @above)
      end

      def to_line
        ::Suggestion.calculate_to_line(@line, @below)
      end

      private

      def diff
        Gitlab::Diff::SuggestionDiff.new(self)
      end

      def line_break_chars(line)
        match = /\r\n|\r|\n/.match(line)
        match[0] if match
      end
    end
  end
end
