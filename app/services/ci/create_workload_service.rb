# frozen_string_literal: true

module Ci
  # The concept of `Workload` is an abstraction around running arbitrary compute on our `CI::Runners` infrastructure.
  # Right now this class is simply a wrapper around constructing a `Ci::Pipeline` but we've identified a need in many
  # parts of the GitLab application to create these workloads. Also see:
  #   1. https://gitlab.com/gitlab-org/gitlab/-/issues/328489
  #   2. https://gitlab.com/gitlab-com/content-sites/handbook/-/merge_requests/10811
  #
  # In the future it's likely that this class will persist additional models and the concept of a `Workload` may become
  # first class. For that reason we abstract users from the underlying `Ci::Pipeline` semantics.
  class CreateWorkloadService < BaseService
    MAX_RUNTIME = 2.hours

    SUPPORTED_SOURCES = [:duo_workflow, :workspace].freeze

    def execute
      source = validate_source!
      ref = @params[:create_branch] ? create_repository_branch : @project.default_branch_or_main

      service = ::Ci::CreatePipelineService.new(@project, @current_user, ref: ref)
      service.execute(
        source,
        ignore_skip_ci: true,
        save_on_errors: false,
        content: workload_config
      )
    end

    private

    def create_repository_branch
      branch_name = "workloads/#{SecureRandom.hex[0..10]}"
      @project.repository.add_branch(@current_user, branch_name, @project.default_branch_or_main)
      branch_name
    end

    def validate_source!
      return @params[:source] if SUPPORTED_SOURCES.include?(@params[:source])

      raise ArgumentError, "unsupported source `#{@params[:source]}` for workloads"
    end

    def workload_config
      {
        image: @params[:image],
        workload: {
          script: @params[:commands],
          timeout: "#{MAX_RUNTIME} seconds",
          variables: variables,
          artifacts: {
            paths: @params[:artifacts] || []
          }
        }
      }.deep_stringify_keys.to_yaml
    end

    def variables
      @params[:variables].to_h do |variable|
        [variable[:key], variable[:value]]
      end
    end
  end
end
