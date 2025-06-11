# frozen_string_literal: true

require "prawn"
require "prawn-svg"

module Gitlab
  module PDF
    module Security
      class ProjectVulnerabilitiesHistory
        include Prawn::View

        def self.render(pdf, data: nil, height: 250)
          new(pdf, data, height).render
        end

        def initialize(pdf, data, height)
          @pdf = pdf
          @data = process_raw(data)
          @height = height
          @y = pdf.cursor
        end

        def render
          return :noop if @data.blank?

          @pdf.bounding_box([0, @y], width: @pdf.bounds.right, height: @height) do
            @pdf.stroke_bounds
            # SVG table provided by the frontend
            @pdf.svg @data, width: @pdf.bounds.right, height: @height
          end
        end

        private

        def process_raw(data)
          return if data.blank?

          # rubocop:disable Layout/SpaceAfterComma -- linter breaks code
          CGI.unescape(data).delete!("\n")[%r{.*(<svg.*</svg>)},1]
          # rubocop:enable Layout/SpaceAfterComma
        end
      end
    end
  end
end
