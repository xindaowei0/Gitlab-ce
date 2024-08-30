# frozen_string_literal: true

module Ci
  class PipelineCreationMetadata
    attr_reader :id, :project, :status, :pipeline_id

    REDIS_CACHE_KEY = "project:{%{project_full_path}}:ci_pipeline_creations"
    STATUSES = [:creating, :failed, :succeeded].freeze

    def self.find(project:, id:)
      pipeline_creation_data = Rails.cache.read(
        format(REDIS_CACHE_KEY, project_full_path: project.full_path, pipeline_creation_id: id)
      )

      new(
        status: pipeline_creation_data[:status],
        id: id,
        project: project,
        pipeline_id: pipeline_creation_data[:pipeline_id]
      )
    end

    def self.where(merge_request:, status:)
      key = format(REDIS_CACHE_KEY, project_full_path: merge_request.project.full_path)
      pipeline_creations = Rails.cache.read(key)

      pipeline_creations.filter do |_, creation|
        creation[:merge_request_id] == merge_request.id && creation[:status] == status
      end
    end

    def self.generate_id
      SecureRandom.uuid
    end

    def initialize(project:, status: nil, id: nil, pipeline_id: nil, merge_request: nil)
      @id = id || PipelineCreationMetadata.generate_id
      @pipeline_id = pipeline_id
      @project = project
      @merge_request = merge_request
      @status = status || :creating
      @errors = []
    end

    def save
      creation_cache = {
        id => { status: status, pipeline_id: pipeline_id, merge_request_id: merge_request.id, errors: errors }
      }

      if Rails.cache.exist?(project_pipeline_creation_cache_key)
        existing_cache = Rails.cache.read(project_pipeline_creation_cache_key)

        Rails.cache.write(project_pipeline_creation_cache_key, existing_cache.merge(creation_cache))
      else
        Rails.cache.write(project_pipeline_creation_cache_key, creation_cache)
      end
    end

    def update(*)
      cache = Rails.cache.read(project_pipeline_creation_cache_key)

      cache[id] = cache[id].merge(kwargs)

      Rails.cache.write(project_pipeline_creation_cache_key, cache)
    end

    private

    attr_reader :merge_request, :errors

    def project_pipeline_creation_cache_key
      format(REDIS_CACHE_KEY, project_full_path: project.full_path)
    end
  end
end
