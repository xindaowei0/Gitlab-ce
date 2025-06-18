# frozen_string_literal: true

module RapidDiffs
  class CommitPresenter < BasePresenter
    presents ::Commit, as: :resource

    def diffs_stats_endpoint
      view_context.diffs_stats_namespace_project_commit_path
    end

    def diff_files_endpoint
      view_context.diff_files_metadata_namespace_project_commit_path
    end

    def diff_file_endpoint
      view_context.diff_file_namespace_project_commit_path
    end

    protected

    def diffs_stream_resource_url(offset: nil, diff_view: nil)
      view_context.diffs_stream_namespace_project_commit_path(
        offset: offset,
        view: diff_view
      )
    end
  end
end
