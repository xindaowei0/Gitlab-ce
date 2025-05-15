# frozen_string_literal: true

module RapidDiffs
  module Viewers
    class TextViewerComponent < ViewerComponent
      def initialize(diff_file:, disable_syntax_highlight: false)
        super(diff_file: diff_file)
        @disable_syntax_highlight = disable_syntax_highlight
      end

      def hunks
        @diff_file.viewer_hunks(disable_syntax_highlight: @disable_syntax_highlight)
      end
    end
  end
end
