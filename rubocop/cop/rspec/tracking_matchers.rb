# frozen_string_literal: true

require 'rubocop-rspec'

module RuboCop
  module Cop
    module RSpec
      # Prefer to use data-testid helpers for Capybara
      #
      # @example
      #   # bad
      #   find('[data-testid="some-testid"]')
      #   within('[data-testid="some-testid"]')
      #
      #   # good
      #   find_by_testid('some-testid')
      #   within_testid('some-testid')
      #
      class TrackingMatchers < RuboCop::Cop::Base
        MSG = 'Prefer to use custom matcher `%{replacement}(%{track_attribute})`.'

        METHOD_MAP = {
          have_css: 'have_tracking',
          have_selector: 'within_testid'
        }.freeze

        # RESTRICT_ON_SEND = [:have_css, :have_selector].freeze
        RESTRICT_ON_SEND = METHOD_MAP.keys.to_set.freeze

        # @!method find_argument(node)
        def_node_matcher :argument, <<~PATTERN
          (send _ ${RESTRICT_ON_SEND} (str $_) ...)
        PATTERN

        def on_send(node)
          argument(node) do |method, arg|
            replacement_selector = data_tracking_selector(arg)

            next unless replacement_selector

            replacement = METHOD_MAP.fetch(method)
            msg = format(MSG, track_attribute: replacement_selector, replacement: replacement)

            add_offense(node, message: msg)
          end
        end

        private

        def data_tracking_selector(arg)
          arg.match(/^\[data-track-(action|label|property)=["'](.+)["']\]$/) do |matchdata|
            attribute_type, attribute_value = matchdata.captures
            "#{attribute_type.to_sym}: '#{attribute_value}'"
          end
        end
      end
    end
  end
end
