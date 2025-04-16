# frozen_string_literal: true

require "prawn"

module Gitlab
  module Pdf
    class SeverityCounts
      include Prawn::View

      SEVERITIES = %w[Critical High Medium Low Info Unknown]
      COLORS = {
        'Critical' => 'b52b2b',
        'High' => 'f87575',
        'Medium' => 'fca858',
        'Low' => 'fc9403',
        'Info' => '2e78c4',
        'Unknown' => '666666'
      }

      def self.render(pdf, data) = new(pdf, data).render

      def initialize(pdf, data)
        @pdf = pdf
        @data = data
        @width = pdf.bounds.width
        @cell_padding = 10
      end

      def render
        # Light gray background
        @pdf.fill_color 'f5f5f5'
        @pdf.fill_rectangle [0, @pdf.cursor], @width, 50

        # Draw severity counts
        @pdf.bounding_box([0, @pdf.cursor], width: @width, height: 50) do
          SEVERITIES.each_with_index do |severity, i|
            x = i * (@width / SEVERITIES.length)
            width = @width / SEVERITIES.length

            # Draw label
            @pdf.fill_color COLORS[severity]
            @pdf.text_box(
              severity,
              at: [x + @cell_padding, 40],
              width: width - (2 * @cell_padding),
              align: :left,
              size: 10
            )

            # Draw count
            @pdf.fill_color '000000'
            @pdf.text_box(
              @data[severity.downcase].to_s,
              at: [x + @cell_padding, 20],
              width: width - (2 * @cell_padding),
              align: :left,
              size: 14,
              style: :bold
            )
          end
        end
      end
    end
  end
end
