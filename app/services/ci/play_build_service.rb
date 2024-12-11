# frozen_string_literal: true

module Ci
  class PlayBuildService
    def initialize(current_user:, build:, variables: nil)
      @current_user = current_user
      @build = build
      @variables = variables
      @project = build.project
    end

    def execute!
      ::Gitlab::Auth::Identity.with_composite_identity(primary_user: current_user, scoped_user: build.scoped_user) do
        play_or_retry!
      end
    end

    private

    attr_reader :current_user, :build, :variables, :project

    def play_or_retry!
      check_access!

      Ci::EnqueueJobService.new(build, current_user: current_user, variables: variables || []).execute
    rescue StateMachines::InvalidTransition
      retry_build(build.reset)
    end

    def retry_build(build)
      Ci::RetryJobService.new(project, current_user).execute(build)[:job]
    end

    def check_access!
      raise Gitlab::Access::AccessDeniedError unless Ability.allowed?(current_user, :play_job, build)

      if variables.present? && !Ability.allowed?(current_user, :set_pipeline_variables, project)
        raise Gitlab::Access::AccessDeniedError
      end
    end
  end
end

Ci::PlayBuildService.prepend_mod_with('Ci::PlayBuildService')
