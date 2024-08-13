# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class Build < Chain::Base
          def perform!
            @pipeline.assign_attributes(
              source: @command.source,
              project: @command.project,
              ref: @command.ref,
              sha: @command.sha,
              before_sha: @command.before_sha,
              source_sha: @command.source_sha,
              target_sha: @command.target_sha,
              tag: @command.tag_exists?,
              trigger_requests: Array(@command.trigger_request),
              user: user_for(@command),
              pipeline_schedule: @command.schedule,
              merge_request: @command.merge_request,
              external_pull_request: @command.external_pull_request,
              locked: @command.project.default_pipeline_lock)
          end

          def break?
            @pipeline.errors.any?
          end

          def user_for(command)
            Feature.enabled?(:use_ci_user_account, command.project) ? current_user : service_user
          end

          def current_user
            @command.current_user
          end

          def service_user
            @project.users.find_by_username("#{project.name}-ci_user") || current_user
          end
        end
      end
    end
  end
end
