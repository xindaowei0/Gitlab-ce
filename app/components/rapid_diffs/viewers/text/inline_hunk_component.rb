# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class InlineHunkComponent < ViewComponent::Base
        with_collection_parameter :diff_hunk

        def initialize(diff_hunk:, file_hash:, file_path:)
          @diff_hunk = diff_hunk
          @file_hash = file_hash
          @file_path = file_path
        end

        def row_label(line)
          return helpers.safe_format(s_('RapidDiffs|New line %{number}'), number: line.new_pos) if line.added?
          return helpers.safe_format(s_('RapidDiffs|Old line %{number}'), number: line.old_pos) if line.removed?

          helpers.safe_format(s_('RapidDiffs|Line %{number}'), number: line.old_pos)
        end
      end
    end
  end
end
