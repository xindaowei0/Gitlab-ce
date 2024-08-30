# frozen_string_literal: true

module Gitlab
  module Diff
    class ToSuggestion
      SUGGESTION_HEADER = "```suggestion:"
      SUGGESTION_FOOTER = "```"

      attr_reader :diff_lines

      # When creating a suggestion for a merge request, we must consider three versions of the file being evaluated:
      # 1. Base - The base version is the version of the file as it exists in the merge request target branch
      # 2. Merge - The merge version is the version of the file as it exists in the merge request source branch
      # 3. Suggestion - The suggestion version is the version of the file as it exists in the supplied diff patch
      #
      # Version prefixes are used to identify which version of the file a line references (base_, merge_, suggestion_)

      def initialize(diff, path, merge_request)
        @diff = diff
        @path = path
        @mr = merge_request

        @diff_lines = []

        parse_diff
      end

      def parse_diff
        lines = Gitlab::Diff::Parser.new.parse(@diff.lines)

        lines.each_with_index do |line, index|
          next if line.text.start_with?("diff --git") && index == 0
          next if line.type == 'match'

          @diff_lines << line
        end
      end

      ### merge_ methods
      def merge_start_line
        @diff_lines.first.old_pos
      end

      def merge_last_removed_line
        @diff_lines.reverse.find(&:removed?).old_pos
      end

      def merge_line_count
        # We subtract the `merge_start_line` from `merge_last_removed_line` since we'll be
        # creating the diff note on the MR diff line corresponding to the `merge_last_removed_line`.
        # This is to ensure that the suggestion will only replace the lines that
        # also exist in the supplied diff patch.
        merge_last_removed_line - merge_start_line
      end

      ### suggestion_ methods
      def suggestion_last_line
        @diff_lines.last.old_pos
      end

      def suggestion_last_added_line
        @diff_lines.reverse.find(&:added?).new_pos
      end

      def remainder_suggestion_line_count
        # We get subtract the position of last added line from the last line in
        # supplied diff patch so we can get the rest of the lines that will need
        # to be replaced by the suggestion.
        #
        # This is needed so we can include the lines that need to be replaced
        # below the line the diff note with suggestion is being posted on.
        suggestion_last_line - suggestion_last_added_line
      end

      def suggestion_target_line
        # We use the `merge_last_removed_line` as the line where we will create the note
        # so the suggestion will show right on the last line that the suggestion will
        # replace. This allows us to show the diff of the lines going to be replaced
        # in the `Overview` tab.
        #
        # We get the `merge_last_removed_line` and find the corresponding line in
        # the base file of the specific file being suggested on.
        #
        # This is to ensure we can create the note on the correct line in the MR diff.
        base_file.diff_lines.find { |line| line.new_line == merge_last_removed_line }
      end

      def suggestion_lines
        array = [SUGGESTION_HEADER + suggestion_meta]

        @diff_lines.each do |line|
          array << line.text(prefix: false) if line.added? || line.unchanged?
        end

        array << SUGGESTION_FOOTER
        array
      end

      def suggestion_meta
        "-#{merge_line_count}+#{remainder_suggestion_line_count}"
      end

      def to_markdown
        suggestion_lines.join("\n")
      end

      def position
        {
          position_type: "text",
          old_path: @path,
          new_path: @path,
          base_sha: @mr.latest_merge_request_diff.base_commit_sha,
          head_sha: @mr.latest_merge_request_diff.head_commit_sha,
          start_sha: @mr.latest_merge_request_diff.start_commit_sha,
          old_line: (suggestion_target_line&.old_pos unless suggestion_target_line.added?),
          new_line: (suggestion_target_line&.new_pos unless suggestion_target_line.removed?),
          ignore_whitespace_change: false
        }
      end

      def to_request
        {
          position: position,
          note: to_markdown,
          type: "DiffNote",
          noteable_type: MergeRequest,
          noteable_id: @mr.id
        }
      end

      private

      def base_file
        diff_options = {
          paths: [@path],
          expanded: true,
          include_stats: false,
          ignore_whitespace_change: false
        }

        @mr.diffs(diff_options).diff_files.first
      end
    end
  end
end
