# frozen_string_literal: true

module Ci
  class CancelPipelineWorker
    include ApplicationWorker

    # lots of updates to ci_builds
    data_consistency :always
    feature_category :continuous_integration
    idempotent!
    deduplicate :until_executed
    urgency :high
    loggable_arguments 1

    def perform(pipeline_id, auto_canceled_by_pipeline_id, options = {})
      current_user = User.find_by_id(options[:current_user_id])

      ::Ci::Pipeline.find_by_id(pipeline_id).try do |pipeline|
        auto_canceled_by_pipeline = ::Ci::Pipeline.find_by_id(auto_canceled_by_pipeline_id)

        # cascade_to_children is false because we iterate through children
        # we also cancel bridges prior to prevent more children
        cascade_to_children = false

        if current_user
          ::Ci::CancelPipelineService.new(
            pipeline: pipeline,
            current_user: current_user,
            cascade_to_children: cascade_to_children,
            auto_canceled_by_pipeline: auto_canceled_by_pipeline
          ).execute
        else
          ::Ci::CancelPipelineService.new(
            pipeline: pipeline,
            current_user: nil,
            cascade_to_children: cascade_to_children,
            auto_canceled_by_pipeline: auto_canceled_by_pipeline
          ).force_execute
        end
      end
    end
  end
end
