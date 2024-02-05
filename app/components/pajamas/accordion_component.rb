# frozen_string_literal: true

# Renders a accordion component
module Pajamas
  class AccordionComponent < Pajamas::Component
    # @param [String] title
    # @param [String] body
    # @param [Symbol] state
    def initialize(title: nil, body: nil, state: :closed)
      @title = title
      @body = body
      @state = filter_attribute(state.to_sym, STATE_OPTIONS)
    end

    delegate :sprite_icon, to: :helpers

    STATE_OPTIONS = [:opened, :closed].freeze

    def icon
      @state == :opened ? "chevron-down" : "chevron-right"
    end

    def body_class
      @state == :opened ? { class: 'show' } : {}
    end
  end
end
