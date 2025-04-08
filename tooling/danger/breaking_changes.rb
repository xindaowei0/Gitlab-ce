# frozen_string_literal: true

module Tooling
  module Danger
    # Plugin to enforce VP approval for breaking changes targeting GitLab 18.0
    #
    # @example Check for breaking changes requirements
    #   breaking_changes.check
    module BreakingChanges
      BREAKING_CHANGE_LABEL = 'breaking change'
      TARGET_MILESTONE = '18.0'
      VP_APPROVAL_MESSAGE = <<~MSG
        ### :warning: Breaking Change VP Approval Required :warning:

        This merge request is labeled as a breaking change targeting GitLab #{TARGET_MILESTONE}.
        As per our release policy, all breaking changes for #{TARGET_MILESTONE} require explicit VP approval before merging.

        **Required Actions:**
        1. Ensure the associated issue has VP approval
        2. Follow the [breaking change documentation guidelines](https://docs.gitlab.com/update/breaking_windows/)

        :lock: This warning is posted in a confidential thread to prevent public disclosure of potentially sensitive information.
      MSG

      def check
        return unless helper.mr_labels.include?(BREAKING_CHANGE_LABEL)
        return unless breaking_change_targets_18_0?

        # Create a confidential thread with the warning message
        warn(VP_APPROVAL_MESSAGE, confidential: true)
      end

      private

      def breaking_change_targets_18_0?
        return true if helper.mr_milestone['title'] == TARGET_MILESTONE

        # Check if any linked issues target 18.0
        helper.mr_json['references']['issues']&.any? do |issue|
          issue['milestone']&.fetch('title', nil) == TARGET_MILESTONE
        end
      end
    end
  end
end
