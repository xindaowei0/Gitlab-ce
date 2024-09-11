# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      ICON_NAMES = {
        up: 'expand-up',
        down: 'expand-down',
        both: 'expand'
      }.freeze

      class ExpandLinesComponent < ViewComponent::Base
        def initialize(direction:)
          @direction = direction
        end

        def icon_name(direction)
          ICON_NAMES[direction]
        end

        def directions
          case @direction
          when :both
            [:both]
          when :up_and_down
            [:down, :up]
          when :up
            [:up]
          when :down
            [:down]
          end
        end
      end
    end
  end
end
