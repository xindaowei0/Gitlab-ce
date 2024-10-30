# frozen_string_literal: true

module MergeRequests
  class ApprovalGroupRule < ApplicationRecord
    belongs_to :approval_rule
    belongs_to :group
  end
end
