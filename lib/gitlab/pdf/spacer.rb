# frozen_string_literal: true

require "prawn"

module Gitlab
  module Pdf
    class Spacer
      include Prawn::View

      def self.render(pdf) = new(pdf).render

      def initialize(pdf)
        @pdf      = pdf
        @color    = '9e9e9e'
        @height   = 10
        @width    = pdf.bounds.right
        @position = [0, @pdf.bounds.top]
      end

      def render
        @pdf.fill_color @color
        @pdf.fill_rectangle(@position, @width, @height)
      end
    end
  end
end
