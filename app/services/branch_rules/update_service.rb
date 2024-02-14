# frozen_string_literal: true

module BranchRules
  class UpdateService < BaseService
    PERMITTED_PARAMS = %i[name].freeze

    def execute
      raise Gitlab::Access::AccessDeniedError unless can_update_branch_rule?

      filter_params
      return update_protected_branch if branch_rule.instance_of?(Projects::BranchRule)

      yield if block_given?

      ServiceResponse.error(message: 'Unknown branch rule type.')
    end

    private

    def can_update_branch_rule?
      can?(current_user, :update_protected_branch, branch_rule)
    end

    def filter_params
      params.slice!(*permitted_params)
    end

    def permitted_params
      PERMITTED_PARAMS
    end

    def update_protected_branch
      service = ProtectedBranches::UpdateService.new(project, current_user, params)

      service_response = service.execute(branch_rule.protected_branch)

      return ServiceResponse.success unless service_response.errors.any?

      ServiceResponse.error(message: service_response.errors.full_messages)
    end
  end
end

BranchRules::UpdateService.prepend_mod
