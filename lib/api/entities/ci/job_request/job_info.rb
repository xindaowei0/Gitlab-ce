# frozen_string_literal: true

module API
  module Entities
    module Ci
      module JobRequest
        class JobInfo < Grape::Entity
          expose :id, :name, :stage

          expose :project_id
          expose :project_name do |build|
            build.project.name
          end
          expose :project_full_path do |build|
            build.project.full_path
          end

          expose :namespace_id do |build|
            build.project.namespace.id
          end
          expose :namespace_name do |build|
            build.project.namespace.name
          end
          expose :namespace_full_path do |build|
            build.project.namespace.full_path
          end

          expose :root_namespace_id do |build|
            build.project.root_namespace.id
          end
          expose :root_namespace_name do |build|
            build.project.root_namespace.name
          end
          expose :root_namespace_full_path do |build|
            build.project.root_namespace.full_path
          end

          expose :organization_id do |build|
            build.project.organization.id
          end
          expose :organization_name do |build|
            build.project.organization.name
          end
          expose :organization_full_path do |build|
            build.project.organization.full_path
          end

          expose :instance_id do
            Gitlab::GlobalAnonymousId.instance_id
          end

          expose :instance_uuid do
            Gitlab::GlobalAnonymousId.instance_uuid
          end

          expose :user_id do |build|
            build.user&.id
          end
          expose :username do |build|
            build.user&.username
          end

          expose :time_in_queue_seconds
          expose :project_jobs_running_on_instance_runners_count
          expose :queue_size, :queue_depth
        end
      end
    end
  end
end
