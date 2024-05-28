# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class EvaluateWorkflowRules < Chain::Base
          include ::Gitlab::Utils::StrongMemoize
          include Chain::Helpers

          def perform!
            @command.workflow_rules_result = workflow_rules_result

            return if workflow_passed?

            if force_pipeline_creation_to_continue?
              # Ensure we empty the existing jobs in the data structure
              # so that if we want to continue (example: Pipeline Execution Policies)
              # we seed an empty pipeline.
              @command.yaml_processor_result&.clear_jobs!

              return
            end

            error(
              'Pipeline filtered out by workflow rules.',
              drop_reason: :filtered_by_workflow_rules
            )
          end

          def break?
            @pipeline.errors.any? || @pipeline.persisted?
          end

          private

          def workflow_passed?
            workflow_rules_result.pass?
          end

          def workflow_rules_result
            strong_memoize(:workflow_rules_result) do
              workflow_rules.evaluate(@pipeline, global_context)
            end
          end

          def workflow_rules
            Gitlab::Ci::Build::Rules.new(
              workflow_rules_config, default_when: 'always')
          end

          def global_context
            Gitlab::Ci::Build::Context::Global.new(
              @pipeline, yaml_variables: @command.yaml_processor_result.root_variables)
          end

          def has_workflow_rules?
            workflow_rules_config.present?
          end

          def workflow_rules_config
            strong_memoize(:workflow_rules_config) do
              @command.yaml_processor_result.workflow_rules
            end
          end

          # Overridden in EE
          def force_pipeline_creation_to_continue?
            false
          end
        end
      end
    end
  end
end

Gitlab::Ci::Pipeline::Chain::EvaluateWorkflowRules.prepend_mod
