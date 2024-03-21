# frozen_string_literal: true

class DiscussionDiffFileEntity < DiffFileBaseEntity
  expose :viewer do |diff_file, options|
    viewer = if options[:position]&.position_type != 'text'
               diff_file.rich_viewer
             else
               diff_file.simple_viewer
             end

    DiffViewerEntity.represent(viewer, options)
  end
end
