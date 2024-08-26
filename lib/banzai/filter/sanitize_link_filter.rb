# frozen_string_literal: true

module Banzai
  module Filter
    # validate links and remove unsafe protocols
    class SanitizeLinkFilter < HTML::Pipeline::Filter
      prepend Concerns::TimeoutFilterHandler
      include Gitlab::Utils::SanitizeNodeLink

      # [href], [src], [data-src], [data-canonical-src]
      CSS = Gitlab::Utils::SanitizeNodeLink::ATTRS_TO_SANITIZE.map {|x| "[#{x}]" }.join(', ')
      XPATH = Gitlab::Utils::Nokogiri.css_to_xpath(CSS).freeze

      def call
        doc.xpath(self.class::XPATH).each do |el|
          sanitize_unsafe_links({ node: el })
        end

        doc
      end

      private

      def render_timeout
        SANITIZATION_RENDER_TIMEOUT
      end

      # If sanitization times out, we can not return partial un-sanitized results.
      # It's ok to allow any following filters to run since this is safe HTML.
      def returned_timeout_value
        HTML::Pipeline.parse(COMPLEX_MARKDOWN_MESSAGE)
      end
    end
  end
end
