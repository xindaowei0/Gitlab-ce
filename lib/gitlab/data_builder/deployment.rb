# frozen_string_literal: true

module Gitlab
  module DataBuilder
    module Deployment
      extend self

      def build(deployment)
        deployable = deployment.deployable
        deployable_url = Gitlab::Routing.url_helpers.project_job_url(deployable.project, deployable)
        {
          object_kind: 'deployment',
          status: deployment.status,
          deployable_id: deployable.id,
          deployable_url: deployable_url,
          environment: deployment.environment.name
        }
      end
    end
  end
end
