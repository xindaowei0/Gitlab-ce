# frozen_string_literal: true

require "prawn"

module Gitlab
  module Pdf
    class SeverityCounts
      include Prawn::View

      def self.render(pdf, data) = new(pdf, data).render

      def initialize(pdf, data)
        @pdf     = pdf
        @headers = %w[Critical High Medium Low Info Unknown]
        @data    = [
          [data['critical'], data['high'], data['medium'], data['low'], data['info'], data['unknown']]
        ].unshift(@headers)

        w = (pdf.bounds.right - pdf.bounds.left) / @headers.count
        @column_widths = {
          0 => w,
          1 => w,
          2 => w,
          5 => w,
          6 => w
        }
      end

      def render
        @pdf.table(
          @data,
          header: true,
          column_widths: @column_widths
        ) do
          cells.padding = 2
          cells.borders = []
          row(0).borders = [:bottom]
          row(0).border_width = 2
          row(0).font_style = :bold
          columns(0..1).borders = [:right]
          row(0).columns(0..1).borders = [:bottom, :right]
        end
      end
    end
  end
end
