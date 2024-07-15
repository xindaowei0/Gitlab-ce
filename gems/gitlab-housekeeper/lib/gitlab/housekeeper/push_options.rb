# frozen_string_literal: true

module Gitlab
  module Housekeeper
    class PushOptions
      attr_accessor :ci_skip
      attr_accessor :merge_request_squash

      def initialize
        @ci_skip = false
        @merge_request_squash = false
      end
    end
  end
end
