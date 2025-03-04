# frozen_string_literal: true

module Gitlab
  module Pdf
    class Info
      include Prawn::View

      def self.render(pdf, data) = new(pdf, data).render

      def initialize(pdf, data)
        @pdf = pdf
        @data = data
        @width = pdf.bounds.width
        @padding = 20
      end

      def render
        # Title section with gradient background
        @pdf.bounding_box([0, @pdf.cursor], width: @width, height: 50) do
          # Light gray background
          @pdf.fill_color 'f5f5f5'
          @pdf.fill_rectangle([0, 50], @width, 50)

          # Title text
          @pdf.fill_color '000000'
          @pdf.font('Helvetica', style: :bold, size: 16) do
            @pdf.text_box(
              "Security Dashboard",
              at: [@padding, 35],
              width: @width - (@padding * 2)
            )
          end
        end

        # Description
        @pdf.move_down 10
        @pdf.font('Helvetica', size: 10) do
          @pdf.text_box(
            "Historical view of open vulnerabilities in the default branch. Excludes vulnerabilities that were resolved or dismissed.",
            at: [@padding, @pdf.cursor],
            width: @width - (@padding * 2),
            color: '666666'
          )
        end

        # Filter list
        @pdf.move_down 30
        draw_filters
      end

      private

      def draw_filters
        filters = [
          "Filters applied:",
          "• Report Type: API Fuzzing, Container Scanning, Coverage Fuzzing, DAST, Dependency Scanning, SAST, Secret Detection",
          "• Status: Detected, Confirmed",
          "• Severity: Critical, High, Medium, Low, Info, Unknown"
        ]

        @pdf.font('Helvetica', size: 9) do
          filters.each do |filter|
            @pdf.text_box(
              filter,
              at: [@padding, @pdf.cursor],
              width: @width - (@padding * 2),
              color: '666666'
            )
            @pdf.move_down 12
          end
        end
      end
    end
  end
end
