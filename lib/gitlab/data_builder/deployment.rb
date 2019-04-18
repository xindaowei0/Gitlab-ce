# frozen_string_literal: true

module Gitlab
  module DataBuilder
    module Deployment
      extend self

      def build(deployment)
        deployable = deployment.deployable
        deployable_url = Gitlab::Routing.url_helpers.project_job_url(deployable.project, deployable)
        commit_url = Gitlab::UrlBuilder.build(deployment.commit)
        {
          object_kind: 'deployment',
          status: deployment.status,
          deployable_id: deployable.id,
          deployable_url: deployable_url,
          environment: deployment.environment.name,
          project: deployment.project.hook_attrs,
          short_sha: deployment.short_sha,
          user: deployment.user.hook_attrs,
          commit_url: commit_url
        }
      end
    end
  end
end
