# frozen_string_literal: true

module RapidDiffs
  module Viewers
    module Text
      class TextViewComponent < ViewComponent::Base
        renders_one :body

        def initialize(column_titles:)
          @column_titles = column_titles
        end
      end
    end
  end
end
