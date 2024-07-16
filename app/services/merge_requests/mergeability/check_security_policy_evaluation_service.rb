# frozen_string_literal: true

module MergeRequests
  module Mergeability
    class CheckSecurityPolicyEvaluationService < CheckBaseService
      identifier :security_policy_evaluation
      description 'Checks whether the security policies are evaluated'

      def execute
        return inactive if project.approval_rules.with_scan_result_policy_read.none?

        if merge_request.scan_result_policy_violations.running.exists?
          failure
        else
          success
        end
      end

      def skip?
        params[:skip_security_policy_check].present?
      end

      def cacheable?
        false
      end
    end
  end
end
