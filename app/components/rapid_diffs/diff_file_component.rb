# frozen_string_literal: true

module RapidDiffs
  class DiffFileComponent < ViewComponent::Base
    include TreeHelper

    def self.previewable_inline?(diff_file)
      !diff_file.too_large? && diff_file.diffable? && diff_file.text?
    end

    def initialize(diff_file:, parallel_view: false)
      @diff_file = diff_file
      @parallel_view = parallel_view
    end

    def id
      @diff_file.file_identifier_hash
    end

    def server_data
      project = @diff_file.repository.project
      params = tree_join(@diff_file.content_sha, @diff_file.file_path)
      {
        viewer: viewer_component.viewer_name,
        blob_diff_path: project_blob_diff_path(project, params)
      }
    end

    def viewer_component
      previewable = !@diff_file.too_large? && !@diff_file.collapsed? && @diff_file.diffable?
      if previewable && @diff_file.text_diff?
        return Viewers::Text::ParallelViewComponent if @parallel_view

        return Viewers::Text::InlineViewComponent
      end

      Viewers::NoPreviewComponent
    end
  end
end
