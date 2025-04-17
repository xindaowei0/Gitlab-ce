# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class ParallelHunkComponent < ViewComponent::Base
        with_collection_parameter :diff_hunk

        def initialize(diff_hunk:, file_hash:, file_path:)
          @diff_hunk = diff_hunk
          @file_hash = file_hash
          @file_path = file_path
        end

        def sides(line_pair)
          [
            {
              line: line_pair[:left],
              position: :old,
              border: :right
            },
            {
              line: line_pair[:right],
              position: :new,
              border: :both
            }
          ]
        end

        def row_label(pair)
          left, right = pair.values_at(:left, :right)
          return helpers.safe_format(s_('RapidDiffs|New line %{number}'), number: right.new_pos) if left.nil?
          return helpers.safe_format(s_('RapidDiffs|Old line %{number}'), number: left.old_pos)  if right.nil?

          if left.removed? && right.added?
            return helpers.safe_format(s_('RapidDiffs|Old line %{old} against new line %{new}'),
              old: left.old_pos, new: right.new_pos)
          end

          if left.old_pos != right.new_pos
            return helpers.safe_format(s_('RapidDiffs|Line %{left} is now line %{right}'),
              left: left.old_pos, right: right.new_pos)
          end

          helpers.safe_format(s_('RapidDiffs|Line %{number}'), number: left.old_pos)
        end
      end
    end
  end
end
