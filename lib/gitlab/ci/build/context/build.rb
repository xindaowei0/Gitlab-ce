# frozen_string_literal: true

module Gitlab
  module Ci
    module Build
      module Context
        class Build < Base
          include Gitlab::Utils::StrongMemoize
          include Gitlab::Ci::EnvironmentVariablesHelper

          attr_reader :attributes

          def initialize(pipeline, attributes = {})
            super(pipeline)

            @attributes = attributes
          end

          def variables
            pipeline
              .variables_builder
              .scoped_variables_for_pipeline_seed(
                attributes,
                user: pipeline.user,
                trigger_request: pipeline.legacy_trigger,
                environment: seed_environment,
                kubernetes_namespace: seed_kubernetes_namespace
              )
          end
          strong_memoize_attr :variables

          private

          # Copied from `app/models/concerns/ci/deployable.rb#expanded_environment_name`
          # See: https://gitlab.com/gitlab-org/gitlab/-/issues/479126
          def seed_environment
            expanded_environment_name(
              environment: attributes[:environment],
              variables_provider: -> { simple_variables.sort_and_expand_all }
            )
          end

          # Copied from `app/models/concerns/ci/deployable.rb#expanded_kubernetes_namespace`
          # See: https://gitlab.com/gitlab-org/gitlab/-/issues/479126
          def seed_kubernetes_namespace
            expanded_kubernetes_namespace(
              environment: attributes[:environment],
              kubernetes_options: attributes[:options]&.dig(:environment),
              variables_provider: -> { simple_variables }
            )
          end

          def simple_variables
            pipeline.variables_builder.scoped_variables_for_pipeline_seed(
              attributes,
              environment: nil, kubernetes_namespace: nil, user: pipeline.user, trigger_request: pipeline.legacy_trigger
            )
          end
          strong_memoize_attr :simple_variables
        end
      end
    end
  end
end
