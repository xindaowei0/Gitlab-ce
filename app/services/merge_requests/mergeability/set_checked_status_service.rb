# frozen_string_literal: true

module MergeRequests
  module Mergeability
    class SetCheckedStatusService < CheckBaseService
      def initialize(merge_request:)
        @merge_request = merge_request
      end

      def execute(checks)
        checks.each do |check_class|
          check = check_class.new(merge_request: merge_request, params: {})

          redis_interface.set_checked_check(check)
        end
      end
    end
  end
end
