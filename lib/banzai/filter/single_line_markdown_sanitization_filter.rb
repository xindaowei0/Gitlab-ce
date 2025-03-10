# frozen_string_literal: true

module Banzai
  module Filter
    # Sanitize HTML produced by Markdown. Allows styling of links and usage of line breaks.
    #
    # Extends Banzai::Filter::BaseSanitizationFilter with specific rules.
    class SingleLineMarkdownSanitizationFilter < Banzai::Filter::BaseSanitizationFilter
      ALLOWLIST = Banzai::Filter::SanitizationFilter::LIMITED.deep_dup.merge(
        elements: Banzai::Filter::SanitizationFilter::LIMITED[:elements] - %w[p pre img ol ul li]
      )
      def call
        super

        doc.children.first.remove if doc.children.first.text.blank?
        doc.children.last.remove if doc.children.last.text.blank?

        doc
      end
    end
  end
end
