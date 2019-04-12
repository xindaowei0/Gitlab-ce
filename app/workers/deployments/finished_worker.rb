# frozen_string_literal: true

module Deployments
  class FinishedWorker
    include ApplicationWorker

    queue_namespace :deployment

    # rubocop: disable CodeReuse/ActiveRecord
    def perform(deployment_id)
      Deployment.find_by(id: deployment_id).try do |deployment|
        data = Gitlab::DataBuilder::Deployment.build(deployment)
        deployment.project.execute_services(data, :deployment_hooks)
      end
    end
    # rubocop: enable CodeReuse/ActiveRecord
  end
end
