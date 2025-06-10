# frozen_string_literal: true

module Gitlab
  module ApprovalRules
    module V2
      class DataMapper
        RULE_TYPE_MAPPING = {
          'regular' => 0,
          'code_owner' => 1,
          'report_approver' => 2,
          'any_approver' => 3
        }.freeze

        def initialize(v1_rule)
          @v1_rule = v1_rule
        end

        def migrate
          return unless merge_request_level_rule?

          ApplicationRecord.transaction do
            v2_rule = create_v2_rule
            create_merge_request_association(v2_rule)
            migrate_user_associations(v2_rule)
            migrate_group_associations(v2_rule)
            v2_rule
          end
        end

        private

        attr_reader :v1_rule

        def merge_request_level_rule?
          v1_rule.merge_request_id.present?
        end

        def create_v2_rule
          ::MergeRequests::ApprovalRule.create!(
            name: v1_rule.name,
            approvals_required: v1_rule.approvals_required,
            rule_type: map_rule_type(v1_rule.rule_type),
            origin: :merge_request,
            project_id: v1_rule.project.id
          )
        end

        def create_merge_request_association(v2_rule)
          ::MergeRequests::ApprovalRulesMergeRequest.create!(
            approval_rule: v2_rule,
            merge_request: v1_rule.merge_request
          )
        end

        def migrate_user_associations(v2_rule)
          v1_rule.users.find_each do |user|
            ::MergeRequests::ApprovalRulesApproverUser.create!(
              approval_rule: v2_rule,
              user: user
            )
          end
        end

        def migrate_group_associations(v2_rule)
          v1_rule.groups.find_each do |group|
            ::MergeRequests::ApprovalRulesApproverGroup.create!(
              approval_rule: v2_rule,
              group: group
            )
          end
        end

        def map_rule_type(v1_rule_type)
          RULE_TYPE_MAPPING.fetch(v1_rule_type) do
            raise ArgumentError, "Unknown rule type: #{v1_rule_type}"
          end
        end
      end
    end
  end
end
