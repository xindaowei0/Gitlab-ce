# frozen_string_literal: true

require "prawn"

module Gitlab
  module Pdf
    class Header
      include Prawn::View

      GRADIENT_COLORS = [
        'e1c4e5', # Light purple
        'fc6d26', # Orange
        'f5837f'  # Pink
      ].freeze

      def self.render(pdf, data) = new(pdf, data).render

      def initialize(pdf, data)
        @pdf = pdf
        @data = data
        @halfway_point = pdf.bounds.width / 2
      end

      def render
        # The logo and GitLab text
        @pdf.bounding_box([0, @pdf.bounds.top], width: @halfway_point, height: 50) do
          logo_path = Rails.root.join('app/assets/images/gitlab_logo.png')
          @pdf.image logo_path, width: 30, at: [0, @pdf.bounds.top]

          # Position "GitLab" text to the right of the logo
          @pdf.text_box(
            "GitLab",
            at: [40, @pdf.bounds.top], # 40 = logo width (30) + some spacing
            width: 100,
            height: 30,
            valign: :center,
            size: 20,
            style: :bold
          )
        end

        # Then title (right side)
        @pdf.bounding_box([@halfway_point, @pdf.bounds.top], width: @halfway_point, height: 50) do
          @pdf.text_box(
            "Vulnerability Summary | #{Date.current.strftime('%B %-d, %Y')} | 1",
            align: :right,
            valign: :center,
            size: 12
          )
        end

        # Draw gradient bar at bottom of header - outside the bounding boxes
        bar_height = 5
        y_position = @pdf.bounds.top - 45 # Position just below header content

        # Draw gradient by overlapping rectangles with transparency
        GRADIENT_COLORS.each_with_index do |color, i|
          width = @pdf.bounds.right / GRADIENT_COLORS.length
          x_position = i * width

          @pdf.save_graphics_state do
            @pdf.fill_color color
            @pdf.transparent(0.7) do # Adjust transparency to blend colors
              @pdf.fill_rectangle([x_position, y_position], width * 1.5, bar_height)
            end
          end
        end
      end
    end
  end
end
