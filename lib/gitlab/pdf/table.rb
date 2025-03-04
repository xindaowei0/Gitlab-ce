# frozen_string_literal: true

require "prawn"

module Gitlab
  module Pdf
    class Table
      include Prawn::View

      def self.render(pdf, data) = new(pdf, data).render

      def initialize(pdf, data)
        @pdf           = pdf
        @data          = data
        @column_widths = {
          0 => 60,
          1 => 45,
          2 => 80,
          5 => 60,
          6 => 60
        }
      end

      def render
        @pdf.font_size(10) do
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
end
