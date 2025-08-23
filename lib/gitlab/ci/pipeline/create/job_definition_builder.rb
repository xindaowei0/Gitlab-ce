# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Create
        class JobDefinitionBuilder
          include Gitlab::Utils::StrongMemoize

          def initialize(pipeline, jobs)
            @pipeline = pipeline
            @jobs = jobs
            @project = pipeline.project
          end

          def run
            return unless ::Feature.enabled?(:write_to_new_ci_destinations, project)

            find_or_insert_job_definitions.each do |job_definition|
              jobs_by_checksum[job_definition.checksum].each do |job|
                job.build_job_definition_instance(
                  job_definition_id: job_definition.id, partition_id: pipeline.partition_id, project: project
                )
              end
            end
          end

          private

          attr_reader :project, :pipeline, :jobs

          def find_or_insert_job_definitions
            Gitlab::Ci::JobDefinitions::FindOrCreate.new(project.id, pipeline.partition_id, checksum_to_config).execute
          end

          def jobs_by_checksum
            jobs.group_by do |job|
              job.temp_job_definition_attrs[:checksum]
            end
          end
          strong_memoize_attr :jobs_by_checksum

          def checksum_to_config
            jobs_by_checksum.transform_values do |jobs|
              jobs.first.temp_job_definition_attrs[:config]
            end
          end
        end
      end
    end
  end
end
