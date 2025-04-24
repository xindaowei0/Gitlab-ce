# frozen_string_literal: true

module Issuables
  class ParentReferenceFilter < BaseFilter
    def filter(issuables)
      by_parent_reference(issuables)
    end

    private

    def by_parent_reference(issuables)
      return issuables unless has_parent_reference_param?(params)

      if has_group_path_param?(params)
        # fetch issues by epic iids and group path
      elsif has_project_path_param?(params)
        # fetch issues by epic and project path
      end

      # fetch issues by epic iids and default project or group based on scope (params[:group_id] or params[:project_id])
    end

    def has_parent_reference_param?(specific_params)
      return if specific_params.nil?

      specific_params[:parent_reference].present? &&
        specific_params[:parent_reference].is_a?(Hash)
    end

    def has_group_path_param?(specific_params)
      specific_params.dig(:parent_reference, :group_path).present?
    end

    def has_project_path_param?(specific_params)
      specific_params.dig(:parent_reference, :project_path).present?
    end

    # Todo validate for empty string and empty array
    def parent_reference_iids(specific_params)
      Array(specific_params.dig(:parent_reference, :iids))
    end
  end
end
