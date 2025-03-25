# frozen_string_literal: true

module Projects
  module BranchRules
    class Rule < ApplicationRecord
      include Projects::SquashOption

      belongs_to :project, optional: false
      belongs_to :protected_branch, optional: true

      scope :for_all_protected_branches, -> { where(protected_branch: nil) }
      def branch_rule
        if protected_branch_id.present?
          ::Projects::BranchRule.new(project, protected_branch)
        else
          ::Projects::AllProtectedBranchesRule.new(project)
        end
      end
    end
  end
end
