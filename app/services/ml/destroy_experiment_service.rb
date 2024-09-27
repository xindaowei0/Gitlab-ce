# frozen_string_literal: true

module Ml
  class DestroyExperimentService
    def initialize(project, experiment, user)
      @project = project
      @experiment = experiment
      @user = user
    end

    def execute
      if @experiment.destroy
        # audit_destroy_event
        ServiceResponse.success(payload: payload)
      else
        ServiceResponse.error(message: @experiment.errors.full_messages, payload: payload)
      end
    end

    private

    def payload
      { experiment: @experiment }
    end

    def audit_destroy_event
      audit_context = {
        name: 'ml_experiment_destroyed',
        author: @user,
        scope: @experiment.project,
        target: @experiment,
        message: "MlExperiment #{@experiment.name} destroyed"
      }

      ::Gitlab::Audit::Auditor.audit(audit_context)
    end
  end
end
