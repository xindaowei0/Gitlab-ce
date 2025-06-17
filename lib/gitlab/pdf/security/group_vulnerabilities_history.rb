# frozen_string_literal: true

require "prawn"
require "prawn-svg"

module Gitlab
  module PDF
    module Security
      class GroupVulnerabilitiesHistory
        include Prawn::View

        # the SVG provided by the frontend uses CSS variables, but
        # prawn-svg does not support CSS variables. We will gsub in
        # hardedcoded colors for the CSS variable we care about.
        CSS_TRANSLATIONS = [
          ['var(--gl-chart-axis-line-color)', '#dddddd'],
          ['var(--gl-text-color-default)', '#333333'],
          ['var(--gl-chart-axis-text-color)', '#666666']
        ].freeze

        def self.render(pdf, data: nil)
          new(pdf, data).render
        end

        def initialize(pdf, data)
          @pdf = pdf
          @data = data
          @svg_data = nil
          @height = 250
          @svg_height = 200
          @y = pdf.cursor
        end

        def render
          return :noop if @data.blank?

          @pdf.bounding_box([0, @y], width: @pdf.bounds.right, height: @height) do
            # draw the slightly off-white background
            @pdf.save_graphics_state
            @pdf.fill_color "F9F9F9"
            @pdf.fill_rectangle [0 - 10, @pdf.bounds.top], @pdf.bounds.right + 10, @height
            @pdf.restore_graphics_state

            @pdf.move_down 10

            # draw the title
            @pdf.text_box(
              s_('Vulnerability History'),
              at: [0, @pdf.cursor],
              width: @pdf.bounds.right, height: 20,
              align: :center, style: :bold, size: 16)

            @pdf.move_down 10

            @pdf.bounding_box([0, @pdf.cursor], width: @pdf.bounds.right, height: @height - 40) do
              # SVG from the frontend
              @pdf.svg @svg_data, width: @pdf.bounds.right, height: @svg_height

              @pdf.move_down 20
              legend_y = @pdf.cursor

              # draw the slightly off-white background
              @pdf.save_graphics_state
              @pdf.stroke_color "dddddd"
              @pdf.stroke_line([0, legend_y + 20], [@pdf.bounds.right, legend_y + 20])
              @pdf.restore_graphics_state
            end
          end
        end

        private

        def process_raw_svg(data)
          return if data.blank?

          svg = CGI.unescape(data).delete!("\n")[%r{(<svg.*</svg>)}, 1]
          CSS_TRANSLATIONS.each { |css_variable, color| svg.gsub!(css_variable, color) }

          svg
        end
      end
    end
  end
end
