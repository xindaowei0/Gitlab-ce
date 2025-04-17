# frozen_string_literal: true

module RapidDiffs
  module Viewers
    class ViewerComponent < ViewComponent::Base
      def self.viewer_name
        raise NotImplementedError
      end

      def initialize(diff_file:)
        @diff_file = diff_file
      end

      def change_summary
        added_line_pairs = []
        removed_line_pairs = []
        @diff_file.viewer_hunks.each do |viewer_hunk|
          added_line_pairs << [viewer_hunk.lines.find(&:added?), viewer_hunk.lines.reverse_each.find(&:added?)]
          removed_line_pairs << [viewer_hunk.lines.find(&:removed?), viewer_hunk.lines.reverse_each.find(&:removed?)]
        end
        added_lines = line_pairs_summary(added_line_pairs, ->(line) { line.new_pos }).reject(&:nil?).join(', ')
        removed_lines = line_pairs_summary(removed_line_pairs, ->(line) { line.old_pos }).reject(&:nil?).join(', ')

        helpers.safe_format(s_('RapidDiffs|Changed line numbers, added: %{added}; removed: %{removed}'),
          added: added_lines, removed: removed_lines)
      end

      def line_pairs_summary(line_pairs, get_position)
        line_pairs.map do |pair|
          next if pair[0].nil?
          next get_position.call(pair[0]) if pair[0] == pair[1]

          "#{get_position.call(pair[0])}-#{get_position.call(pair[1])}"
        end
      end
    end
  end
end
