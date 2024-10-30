# frozen_string_literal: true

module MergeRequests
  class ApprovalMergeRequestRule < ApplicationRecord
    belongs_to :merge_request
    belongs_to :approval_rule
  end
end
