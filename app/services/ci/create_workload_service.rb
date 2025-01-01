# frozen_string_literal: true

module Ci
  class CreateWorkloadService < BaseService
    MAX_RUNTIME = 1.week

    def execute(
      image:,
      run_until_cancelled: false,
      script: [],
      variables: [],
      # TODO: Should we require/allow the client to provide an id? It's only used for branch name for now but in future
      # we may actually be creating this in the database.
      workload_id: SecureRandom.hex[0..10],
      create_branch: false
    )
      @image = image
      @run_until_cancelled = run_until_cancelled
      @script = script
      @workload_id = workload_id

      ref = @project.default_branch_or_main

      if create_branch
        ref = create_branch_from(ref)
      end

      service = ::Ci::CreatePipelineService.new(@project, @current_user, ref: ref)

      response = service.execute(
        :workload,
        ignore_skip_ci: true,
        save_on_errors: false,
        content: pipeline_config,
        variables_attributes: variables
      )

      pipeline = response.payload

      if response.success?
        ServiceResponse.success(payload: { pipeline: pipeline.id }, message: 'Pipeline execution started')
      else
        ServiceResponse.error(message: 'Pipeline creation failed', reason: :bad_request)
      end
    end

    private

    def pipeline_config
      config = base_pipeline_config
      config.deep_stringify_keys.to_yaml
    end

    def base_pipeline_config
      {
        image: @image,
        workload: {
          script: config_script
        }
      }
    end

    def create_branch_from(ref)
      branch_name = "workloads/#{@workload_id}"
      @project.repository.add_branch(@current_user, branch_name, ref)
      branch_name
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
