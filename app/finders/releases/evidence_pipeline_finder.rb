# frozen_string_literal: true

module Releases
  class EvidencePipelineFinder
    include Gitlab::Utils::StrongMemoize

    attr_reader :project, :params

    def initialize(project, params = {})
      @project = project
      @params = params
    end

    def execute
      # TODO: remove this with the release creation moved to it's own form https://gitlab.com/gitlab-org/gitlab/-/issues/214245
      return params[:evidence_pipeline] if params[:evidence_pipeline]

      return unless sha

      cache_key = "project:#{project.id}:latest_ci_pipeline:#{sha}"

      cached_attributes = Rails.cache.fetch(cache_key, expires_in: 1.hour) do
        project.ci_pipelines.for_sha(sha).last&.attributes
      end

      ::Ci::Pipeline.new(cached_attributes) if cached_attributes
    end

    private

    def repository
      strong_memoize(:repository) do
        project.repository
      end
    end

    def existing_tag
      strong_memoize(:existing_tag) do
        repository.find_tag(tag_name)
      end
    end

    def tag_name
      params[:tag]
    end

    def ref
      params[:ref]
    end

    def sha
      strong_memoize(:sha) do
        existing_tag&.dereferenced_target&.sha || repository&.commit(ref)&.sha
      end
    end
  end
end
