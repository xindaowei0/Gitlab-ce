# frozen_string_literal: true

module Gitlab
  module Access
    # A wrapper around Integer based branch protection levels.
    class BranchProtection
      # @param [Integer] level The branch protection level as an Integer.
      def initialize(level)
        @level = level
      end

      def any?
        @level != PROTECTION_NONE
      end

      def developer_can_push?
        @level == PROTECTION_DEV_CAN_PUSH
      end

      def developer_can_merge?
        @level == PROTECTION_DEV_CAN_MERGE
      end
    end
  end
end
