# frozen_string_literal: true

# Renders a GlCard root element
module Pajamas
  class CardComponent < Pajamas::Component
    # @param [Hash] card_options
    # @param [Hash] header_options
    # @param [Hash] body_options
    # @param [Hash] footer_options
    def initialize(item: {}, card_options: {}, header_options: {}, body_options: {}, footer_options: {})
      @card_options = card_options
      @header_options = header_options
      @body_options = body_options
      @footer_options = footer_options
      @item = item
    end

    with_collection_parameter :item
    renders_one :header
    renders_one :body
    renders_one :footer

    private

    attr_reader :item

    def parsed_header?
      header? || item[:header].present?
    end

    def parsed_header
      header || item[:header]
    end

    def parsed_body
      body || item[:body]
    end
  end
end
