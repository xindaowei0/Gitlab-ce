# frozen_string_literal: true

module RapidDiffs
  class CompareRevisionsDiffFileComponent < ViewComponent::Base
    with_collection_parameter :diff_file

    attr_reader :diff_file

    def initialize(diff_file:, parallel_view: false)
      @diff_file = diff_file
      @parallel_view = parallel_view
    end

    def additional_menu_items
      [
        view_file_item
      ].compact
    end

    private

    def view_file_item
      return unless @diff_file.content_sha

      project = @diff_file.repository.project
      file_path = @diff_file.new_path || @diff_file.old_path
      commit_sha = @diff_file.content_sha

      view_path = helpers.project_blob_path(project, helpers.tree_join(commit_sha, file_path))

      {
        text: helpers.safe_format(
          s_('MergeRequests|View file @ %{commitId}'),
          commitId: @diff_file.content_sha[0..7]
        ),
        href: view_path,
        extraAttrs: { target: '_blank' },
        position: 1
      }
    end
  end
end
