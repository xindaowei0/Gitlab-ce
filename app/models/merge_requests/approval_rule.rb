# frozen_string_literal: true

module MergeRequests
  class ApprovalRule < ApplicationRecord
    has_many :approval_merge_request_rules
    has_many :merge_requests, through: :merge_request_approval_rules

    has_many :approval_project_rules
    has_many :projects, through: :project_approval_rules

    has_many :approval_group_rules
    has_many :groups, through: :group_approval_rules
  end
end
