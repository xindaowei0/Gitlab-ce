# frozen_string_literal: true

module MergeRequests
  class ApprovalProjectRule < ApplicationRecord
    belongs_to :approval_rule
    belongs_to :project
  end
end
