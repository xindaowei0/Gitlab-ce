# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Prerequisite
        class ManagedResource < Base
          ManagedResourceError = Class.new(StandardError)

          attr_reader :completed

          DEFAULT_TEMPLATE_NAME = "default"

          def unmet?
            return false unless valid_for_managed_resources?(environment:, build:)
            return false unless resource_management_enabled?

            !managed_resource&.completed?
          end

          def complete!
            return unless unmet?

            managed_resource = create_managed_resource

            response = ensure_environment
            if response.errors.any?
              managed_resource.update!(status: :failed)
              raise ManagedResourceError, response.errors
            else
              managed_resource.update!(status: :completed)
            end
          end

          private

          def resource_management_enabled?
            authorizations = ::Clusters::Agents::Authorizations::CiAccess::Finder.new(build.project)
                                                                                 .project_and_group_authorizations

            authorizations.any? do |auth|
              auth.agent_id == environment.cluster_agent.id && auth.config.dig('resource_management', 'enabled') == true
            end
          end

          def ensure_environment
            template = begin
              kas_client.get_environment_template(environment: environment, template_name: DEFAULT_TEMPLATE_NAME)
            rescue GRPC::NotFound
              kas_client.get_default_environment_template
            end

            rendered_template = kas_client.render_environment_template(
              template: template,
              environment: environment,
              build: build)

            kas_client.ensure_environment(
              template: rendered_template,
              environment: environment,
              build: build)
          end

          def valid_for_managed_resources?(environment:, build:)
            environment&.cluster_agent && environment.project && build && build.user
          end

          def kas_client
            @kas_client ||= Gitlab::Kas::Client.new
          end

          def environment
            build.deployment&.environment
          end

          def managed_resource
            build.managed_resource
          end

          def create_managed_resource
            return managed_resource if managed_resource

            Clusters::Agents::ManagedResource.create!(
              build: build,
              project: build.project,
              environment: environment,
              cluster_agent: environment.cluster_agent)
          end
        end
      end
    end
  end
end
