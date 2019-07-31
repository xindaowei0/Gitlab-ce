# frozen_string_literal: true

class BuildProcessWorker
  include ApplicationWorker
  include PipelineQueue

  queue_namespace :pipeline_processing

  # rubocop: disable CodeReuse/ActiveRecord
  def perform(build_id)
    Ci::Build.find_by(id: build_id)
      .try(:process!)
  end
  # rubocop: enable CodeReuse/ActiveRecord
end
