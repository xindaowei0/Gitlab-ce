# frozen_string_literal: true

class PackRefsWorker
  include ApplicationWorker

  def perform(project_id)
    project = Project.find_by_id(project_id)
    repository = project&.repository&.raw_repository
    return unless repository

    repository.pack_refs
  end
end
