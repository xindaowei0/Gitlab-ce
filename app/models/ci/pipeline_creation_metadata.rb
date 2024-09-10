# frozen_string_literal: true

# This class represents the metadata for the pipeline creation process up until it succeeds and is persisted or fails
# It has the "creating" status until it succeeds or fails.
# It stores the data in Redis and it is retained for 5 minutes.
# The structure of the data is:
# {
#   "project:{PROJECT_FULL_PATH}:ci_pipeline_creations: {
#     "CREATION_ID": {
#       "status": "STATUS",
#       "pipeline_id": "PIPELINE_ID",
#       "merge_request_id": "MERGE_REQUEST_ID"
#     }
#   }
# }
# `pipeline_id` is `nil` until the pipeline has been persisted. The pipeline is always persisted on success
# and on failure when `save_on_errors: true`.
# `merge_request_id` is only present for merge request pipelines.
#
module Ci
  class PipelineCreationMetadata
    include ActiveModel::Model

    REDIS_EXPIRATION_TIME = 300
    REDIS_KEY = "project:{%{project_id}}:ci_pipeline_creations"
    STATUSES = %w[creating failed succeeded].freeze

    attr_accessor :id, :merge_request_id, :pipeline_id, :project, :status

    validates :id, :project, :status, presence: true
    validates :status, inclusion: { in: STATUSES }

    class << self
      def find_by(id:, project:)
        creation = read_for_project(project).try(:[], id)

        return unless creation

        new(id: id, project: project, **creation)
      end

      def for_merge_request(merge_request)
        project_pipeline_creations = read_for_project(merge_request.project)

        return [] if project_pipeline_creations.nil?

        project_pipeline_creations.filter_map do |id, creation|
          if creation['merge_request_id'] == merge_request.id && creation['status'] == 'creating'
            new(creation.merge(id: id, project: merge_request.project))
          end
        end
      end

      def read_for_project(project)
        Gitlab::Redis::SharedState
          .with { |redis| redis.get(project_cache_key(project)) }
          .then { |cached_value| Gitlab::Json.parse(cached_value) }
      end

      def write_for_project(project, value)
        Gitlab::Json.dump(value).then do |json_value|
          Gitlab::Redis::SharedState
            .with { |redis| redis.set(project_cache_key(project), json_value, ex: REDIS_EXPIRATION_TIME) }
        end
      end

      def project_cache_key(project)
        format(REDIS_KEY, project_id: project.id)
      end

      def generate_id
        SecureRandom.uuid
      end
    end

    def save
      return false unless valid?

      existing_cache = self.class.read_for_project(project)

      if existing_cache.present?
        self.class.write_for_project(project, existing_cache.merge(cache_value))
      else
        self.class.write_for_project(project, cache_value)
      end
    end

    private

    def cache_value
      {
        id => {
          merge_request_id: merge_request_id,
          pipeline_id: pipeline_id,
          status: status
        }
      }
    end
  end
end
