# frozen_string_literal: true

module Banzai
  module Pipeline
    class SingleLineMarkdownPipeline < BasePipeline
      def self.filters
        @filters ||= FilterArray[
          Filter::MarkdownFilter,
          Filter::ConvertTextToDocFilter,
          Filter::SingleLineMarkdownSanitizationFilter,
          Filter::SanitizeLinkFilter,
          Filter::EmojiFilter,
          Filter::CustomEmojiFilter,
          Filter::ExternalLinkFilter,
          *reference_filters
        ]
      end

      def self.reference_filters
        [
          Filter::References::IssueReferenceFilter,
          Filter::References::WorkItemReferenceFilter,
          Filter::References::ExternalIssueReferenceFilter,
          Filter::References::MergeRequestReferenceFilter,
          Filter::References::SnippetReferenceFilter,
          Filter::References::CommitRangeReferenceFilter,
          Filter::References::CommitReferenceFilter,
          Filter::References::AlertReferenceFilter,
          Filter::References::FeatureFlagReferenceFilter
        ]
      end

      def self.transform_context(context)
        super.merge(
          allowlist: Banzai::Filter::SingleLineMarkdownSanitizationFilter::ALLOWLIST,
          no_header_anchors: true,
          no_sourcepos: true
        )
      end
    end
  end
end

Banzai::Pipeline::SingleLinePipeline.prepend_mod_with('Banzai::Pipeline::SingleLinePipeline')
