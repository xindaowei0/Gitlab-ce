# frozen_string_literal: true

module Ci
  module JobFactoryHelpers
    # Temp job definitions should not change in normal operation;
    # only use this method as a helper in factory definitions.
    def self.mutate_temp_job_definition(job, **new_config)
      updated_config = (job.job_definition&.config || job.temp_job_definition&.config || {}).deep_merge(new_config)

      new_temp_job_definition = ::Ci::JobDefinition.fabricate(
        config: updated_config,
        project_id: job.pipeline.project.id,
        partition_id: job.pipeline.partition_id
      )

      new_temp_job_definition.validate!
      job.temp_job_definition = new_temp_job_definition
    end
  end
end
