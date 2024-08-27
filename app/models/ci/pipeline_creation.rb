# frozen_string_literal: true

module Ci
  class PipelineCreation
    attr_reader :id, :project, :status, :pipeline_id

    STATUSES = [:creating, :failed, :succeeded].freeze
    REDIS_KEY = "project:{%{project_full_path}}:ci_pipeline_creation:{%{pipeline_creation_id}}"

    def self.find(project:, id:)
      cached = Rails.cache.read(format(REDIS_KEY, project_full_path: project.full_path, pipeline_creation_id: id))

      new(
        status: cached[:status],
        id: id,
        project: project,
        pipeline_id: cached[:pipeline_id]
      )
    end

    def initialize(project:, status:, id: nil, pipeline_id: nil)
      @id = id || generate_id
      @pipeline_id = pipeline_id
      @project = project
      @status = status
    end

    private

    def generate_id
      SecureRandom.uuid
    end
  end
end
