# frozen_string_literal: true

module RapidDiffs
  module Viewers
    class ViewerComponent < ViewComponent::Base
      def self.viewer_name
        raise NotImplementedError
      end

      # support custom arguments required by some child classes
      def initialize(diff_file:, **_)
        @diff_file = diff_file
      end
    end
  end
end
