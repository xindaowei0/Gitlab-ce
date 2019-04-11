# frozen_string_literal: true

module Deployments
  class FinishedWorker
    include ApplicationWorker

    queue_namespace :deployment

    def perform(deployment_id)
      data = {object_kind: 'deployment'}

      Deployment.find_by(id: deployment_id).try do |deployment|
        deployment.project.execute_services(data, :deployment_hooks)
      end
    end
  end
end
