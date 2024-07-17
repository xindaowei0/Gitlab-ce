# frozen_string_literal: true

module Layouts
  class CrudComponent < ViewComponent::Base
    # @param [String] title
    # @param [String] description
    # @param [Number] count
    # @param [String] icon
    # @param [String] toggle_text
    # @param [Hash] options
    # @param [Hash] form_options
    # @param [Hash] toggle_options
    def initialize(
      title, description: nil, count: nil, count_class: nil, icon: nil,
      toggle_text: nil, options: {}, form_options: {}, toggle_options: {}
    )
      @title = title
      @description = description
      @count = count
      @count_class = count_class
      @icon = icon
      @toggle_text = toggle_text
      @options = options
      @form_options = form_options
      @toggle_options = toggle_options
    end

    renders_one :description
    renders_one :actions
    renders_one :body
    renders_one :form
    renders_one :footer
    renders_one :pagination

    def button_options_attrs
      data = @toggle_options[:data] || {}
      data[:testid] = 'crud-action-toggle' unless data[:testid]

      @toggle_options.merge({
        class: ['js-toggle-button js-toggle-content', @toggle_options[:class]].flatten.compact,
        data: data
      })
    end

    def form_options_attrs
      data = @form_options[:data] || {}
      data[:testid] = 'crud-form' unless data[:testid]

      @toggle_options.merge({
        class: [('gl-hidden js-toggle-content' if @toggle_text), @form_options[:class]].flatten.compact,
        data: data
      })
    end

    delegate :sprite_icon, to: :helpers
  end
end
