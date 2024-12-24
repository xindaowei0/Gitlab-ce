# frozen_string_literal: true

module Ci
  class CreateWorkloadService < BaseService
    MAX_RUNTIME = 1.week

    def execute(
      image:,
      http_tunnel: nil,
      run_until_cancelled: false,
      script: [],
      create_branch: false
    )
      @image = image
      @http_tunnel = http_tunnel
      @run_until_cancelled = run_until_cancelled
      @script = script

      service = ::Ci::CreatePipelineService.new(@project, @current_user, ref: @project.default_branch_or_main)

      response = service.execute(
        :workload,
        ignore_skip_ci: true,
        save_on_errors: false,
        content: pipeline_config,
        variables_attributes: []
      )

      # TODO: Deal with @http_tunnel

      # TODO: Create branch if create_branch set to deal with https://gitlab.com/gitlab-org/gitlab/-/issues/499228

      pipeline = response.payload

      if response.success?
        ServiceResponse.success(payload: { pipeline: pipeline.id }, message: 'Pipeline execution started')
      else
        ServiceResponse.error(message: 'Pipeline creation failed', reason: :bad_request)
      end
    end

    private

    def pipeline_config
      {
        image: @image,
        workload: {
          script: config_script
        }
      }.deep_stringify_keys.to_yaml
    end

    def config_script
      if @run_until_cancelled
        @script + ["sleep #{MAX_RUNTIME.to_i}"]
      else
        raise "Must specify script if not run_until_cancelled" if @script.empty?
        @script
      end
    end
  end
end
