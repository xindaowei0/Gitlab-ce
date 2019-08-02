# frozen_string_literal: true

module Ci
  class ProcessPipelineService < BaseService
    attr_reader :pipeline

    def execute(pipeline, trigger_build_name = nil)
      @pipeline = pipeline

      # we process builds that do not have `needs`
      success = process_builds_in_stages

      # we process builds that do have `needs`
      success = process_builds_with_needs(trigger_build_name) || success

      @pipeline.update_status

      success
    end

    private

    def process_builds_in_stages
      created_processables_without_needs.stages_indexes.flat_map do |index|
        process_builds_in_stage(index)
      end.any?
    end

    def process_builds_in_stage(index)
      current_status = pipeline.builds.status_for_prior_stages(index)

      return unless HasStatus::COMPLETED_STATUSES.include?(current_status)

      created_processables_without_needs.for_stage_idx(index).select do |build|
        process_build(build, current_status)
      end
    end

    def process_builds_with_needs(trigger_build_name)
      return false unless trigger_build_name

      # if DAG support is disabled we ignore `needs`
      return false unless Feature.enabled?(:ci_dag_support, project)

      created_processables
        .with_needs(trigger_build_name)
        .find_each
        .map(&method(:process_build_with_needs))
        .any?
    end

    def process_build_with_needs(build)
      # we `.map` as we `.preload` it before
      current_status = created_processables.status_for_build_names(
        build.needs.map(&:name))

      return unless HasStatus::COMPLETED_STATUSES.include?(current_status)

      process_build(build, current_status)
    end

    def process_build(build, current_status)
      Gitlab::OptimisticLocking.retry_lock(build) do |subject|
        Ci::ProcessBuildService.new(project, @user)
          .execute(subject, current_status)
      end
    end

    def created_processables_without_needs
      if Feature.enabled?(:ci_dag_support, project)
        created_processables.without_needs
      else
        created_processables
      end
    end

    def created_processables
      pipeline.processables.created
    end
  end
end
