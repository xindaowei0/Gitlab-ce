# frozen_string_literal: true

module ProtectedBranches
  class ApiService < BaseService
    def create
      ::ProtectedBranches::CreateService.new(@project, @current_user, protected_branch_params).execute
    end

    def protected_branch_params
      push_params = AccessLevelParams.new(:push, params)
      merge_params = AccessLevelParams.new(:merge, params)

      {
        name: params[:name],
        push_access_levels_attributes: push_params.access_levels,
        merge_access_levels_attributes: merge_params.access_levels
      }
    end
  end
end
