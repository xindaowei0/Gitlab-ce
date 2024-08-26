# frozen_string_literal: true

module MergeRequests
  module Mergeability
    class CheckMergePeriodService < CheckBaseService
      identifier :merge_period_not_active
      description 'Checks whether a merge period for the merge request is open'

      def execute
        merge_periods = merge_request.merge_periods

        if merge_periods.empty?
          success
        elsif merge_periods.any?(&:within_merge_period?)
          success
        else
          failure
        end
      end

      def skip?
        false
      end

      def cacheable?
        false
      end
    end
  end
end
