# frozen_string_literal: true

module RapidDiffs
  class MergeRequestCreationPresenter < BasePresenter
    extend ::Gitlab::Utils::Override

    presents ::MergeRequest, as: :resource

    def diffs_stats_endpoint
      view_context.project_new_merge_request_diffs_stats_path(resource.project, **path_params)
    end

    def diff_files_endpoint
      view_context.project_new_merge_request_diff_files_metadata_path(resource.project, **path_params)
    end

    def diff_file_endpoint
      view_context.project_new_merge_request_diff_file_path(resource.project, **path_params)
    end

    protected

    override(:offset)
    def offset
      nil
    end

    def diffs_stream_resource_url(offset: nil, diff_view: nil)
      view_context.project_new_merge_request_diffs_stream_path(
        resource.project,
        **path_params,
        offset: offset,
        view: diff_view
      )
    end

    private

    def path_params
      { merge_request: { source_branch: resource.source_branch, target_branch: resource.target_branch } }
    end
  end
end
