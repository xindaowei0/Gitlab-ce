# frozen_string_literal: true

module Ci
  class PipelineTriggerWorker
    include ApplicationWorker

    data_consistency :always

    queue_namespace :pipeline_creation
    feature_category :pipeline_composition
    urgency :low

    def perform(project_id, user_id, params = {})
      project = Project.find(project_id)
      user = User.find(user_id) if user_id
      params = params.deep_symbolize_keys
      pipeline_creation_id = params[:pipeline_creation_id]
      redis_key = "ci:pipeline_creation:{#{uuid}}:status"

      result = ::Ci::PipelineTriggerService.new(project, user, params).execute

      if result.success
        Rails.cache.write(redis_key, :success)
      else
        Rails.cache.write(redis_key, :failed)
      end
    end
  end
end
