# frozen_string_literal: true

module Banzai
  module Pipeline
    class PlainMarkdownPipeline < BasePipeline
      def self.filters
        FilterArray[
          Filter::MarkdownPreEscapeFilter,
          Filter::DollarMathPreLegacyFilter,
          Filter::BlockquoteFenceLegacyFilter,
          Filter::MarkdownFilter,
          Filter::DollarMathPostLegacyFilter,
          Filter::MarkdownPostEscapeFilter
        ]
      end
    end
  end
end
