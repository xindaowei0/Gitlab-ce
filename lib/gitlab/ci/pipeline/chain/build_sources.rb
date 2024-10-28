# frozen_string_literal: true

module Gitlab
  module Ci
    module Pipeline
      module Chain
        class BuildSources < Chain::Base
          def perform!
            command.pipeline_seed.stages.each do |stage|
              stage.statuses.each do |build|
                next unless build.instance_of?(::Ci::Build)

                build_source = nil

                if pipeline_execution_policy_build?(build)
                  build_source = 'pipeline_execution_policy'
                elsif scan_execution_policy_build?(build)
                  build_source = 'scan_execution_policy'
                end

                build.build_build_source(source: build_source,
                  pipeline_source: pipeline.source,
                  project_id: project.id)
              end
            end
          end

          def break?
            pipeline.errors.any?
          end

          private

          def pipeline_execution_policy_build?(build)
            build.options&.dig(:execution_policy_job)
          end

          def scan_execution_policy_build?(build)
            scan_types = ::Security::ScanExecutionPolicy::PIPELINE_SCAN_TYPES
              .map(&:dasherize).join('|')
            build.name.match("^(#{scan_types})-\\d+$")
          end
        end
      end
    end
  end
end
