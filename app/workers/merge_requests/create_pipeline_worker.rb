# frozen_string_literal: true

module MergeRequests
  class CreatePipelineWorker
    include ApplicationWorker

    data_consistency :always

    sidekiq_options retry: 3
    include PipelineQueue

    queue_namespace :pipeline_creation
    feature_category :pipeline_composition
    urgency :high
    worker_resource_boundary :cpu
    idempotent!

    def perform(project_id, user_id, merge_request_id, params = {})
      Gitlab::QueryLimiting.disable!('https://gitlab.com/gitlab-org/gitlab/-/issues/464679')

      project = Project.find_by_id(project_id)
      return unless project

      user = User.find_by_id(user_id)
      return unless user

      merge_request = MergeRequest.find_by_id(merge_request_id)
      return unless merge_request

      allow_duplicate = params.with_indifferent_access[:allow_duplicate]
      push_options = params.with_indifferent_access[:push_options]
      pipeline_creation = ::Ci::PipelineCreationMetadata.new(
        id: params[:pipeline_creation_id],
        project: project,
        merge_request: merge_request
      )

      pipeline_creation.save

      create_pipeline_result = MergeRequests::CreatePipelineService
        .new(
          project: project,
          current_user: user,
          params: { allow_duplicate: allow_duplicate, push_options: push_options }
        ).execute(merge_request)

      if create_pipeline_result.success?
        pipeline_creation.update(status: :succeeded, pipeline_id: create_pipeline_result.payload.id)
      else
        pipeline_creation.update(status: :failed, errors: [create_pipeline_result.message])
      end

      merge_request.update_head_pipeline

      after_perform(merge_request)
    end

    private

    def after_perform(_merge_request)
      # overridden in EE
    end
  end
end

MergeRequests::CreatePipelineWorker.prepend_mod
