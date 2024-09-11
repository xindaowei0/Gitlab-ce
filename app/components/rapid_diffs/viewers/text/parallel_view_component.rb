# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class ParallelViewComponent < ViewerComponent
        include ::Gitlab::Utils::StrongMemoize

        def self.viewer_name
          'text_parallel'
        end

        def diff_hunks
          ::Gitlab::Diff::Hunk.init_from_diff_lines(@diff_file.diff_lines_with_match_tail)
        end

        def file_hash
          @diff_file.file_hash
        end
        strong_memoize_attr :file_hash

        def column_titles
          [
            s_('RapidDiffs|Original line number'),
            s_('RapidDiffs|Original line'),
            s_('RapidDiffs|Diff line number'),
            s_('RapidDiffs|Diff line')
          ]
        end
      end
    end
  end
end
