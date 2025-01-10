# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Prerequisite
        class ManagedResource < Base
          attr_reader :completed

          def initialize(build)
            super
            @completed = false
          end

          def unmet?
            # TODO: Check "resource_management.enabled" flag. Return false if not enabled.

            !completed
          end

          def complete!
            return unless unmet?

            return unless valid_for_managed_resources?(environment:, build:)

            ensure_environment

            @completed = true
          end

          private

          def ensure_environment
            template = kas_client.get_default_environment_template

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
            build.deployment.environment
          end
        end
      end
    end
  end
end
