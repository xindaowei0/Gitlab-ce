# frozen_string_literal: true

module Deployments
  class FinishedWorker
    include ApplicationWorker

    queue_namespace :deployment

    def perform(deployment_id)
      Deployment.find_by_id(deployment_id).try do |deployment|
        data = Gitlab::DataBuilder::Deployment.build(deployment)
        # In a later MR...
        # deployment.project.execute_hooks(...)
        deployment.project.execute_services(data, :deployment_hooks)
      end
    end
  end
end
