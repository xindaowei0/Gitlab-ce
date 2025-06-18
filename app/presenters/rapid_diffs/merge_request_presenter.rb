# frozen_string_literal: true

module RapidDiffs
  class MergeRequestPresenter < BasePresenter
    presents ::MergeRequest, as: :resource

    def diffs_stats_endpoint
      view_context.diffs_stats_namespace_project_merge_request_path
    end

    def diff_files_endpoint
      view_context.diff_files_metadata_namespace_project_merge_request_path
    end

    def diff_file_endpoint
      view_context.diff_file_namespace_project_merge_request_path
    end

    def should_sort_metadata_files?
      true
    end

    protected

    def diffs_stream_resource_url(offset: nil, diff_view: nil)
      view_context.diffs_stream_namespace_project_merge_request_path(
        offset: offset,
        view: diff_view
      )
    end
  end
end
