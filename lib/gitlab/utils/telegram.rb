# frozen_string_literal: true

module Gitlab
  module Utils
    module Telegram
      ESCAPED = ['_', '\\', '*', '[', ']', '(', ')', '~', '`', '>', '#', '+', '-', '=', '|', '{', '}', '.', '!'].to_h { |c| [c, "\\#{c}"] } # rubocop:disable Rails/IndexWith -- Needed for haml-lint.
      TO_ESCAPE = Regexp.union(ESCAPED.keys)

      # Return a string with all Markdown syntax escaped.
      # @param text [String]
      def escape(text)
        text.gsub(TO_ESCAPE, ESCAPED)
      end
    end
  end
end
