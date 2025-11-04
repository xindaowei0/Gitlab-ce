# frozen_string_literal: true

module Ci
  # Table `p_ci_pipelines` has a unique index on (project_id, iid, partition_id),
  # but it only ensures iid uniqueness within the same partition.
  # This service fixes duplicate iids across different partitions.
  class FixDuplicatePipelineIidsService
    include Gitlab::Utils::StrongMemoize

    def initialize(project_id, iid)
      @project_id = project_id
      @iid = iid
    end

    def execute
      return ServiceResponse.success unless project_pipelines_with_same_iid.size > 1

      InternalId.flush_records!(project_id: project_id, usage: Ci::Pipeline.internal_id_scope_usage)

      # Keep the iid for the oldest pipeline, update all others
      duplicates = project_pipelines_with_same_iid.last(project_pipelines_with_same_iid.size - 1)
      assign_new_iids!(duplicates)

      ServiceResponse.success(
        message: "Found #{duplicates.size} #{'pipeline'.pluralize(duplicates.size)} with duplicate iid `#{iid}`",
        payload: {
          project_id: project_id,
          pipeline_id_to_new_iid: project_pipelines_with_same_iid.to_h { |p| [p.id.to_s, p.iid] }
        }
      )
    end

    private

    attr_reader :project_id, :iid

    # Very unlikely to have > 1 duplicates in normal operation, so we don't
    # need batching/limit. Also, only 1 duplicate per partition can exist.
    def project_pipelines_with_same_iid
      Ci::Pipeline
        .select(:id, :partition_id, :project_id, :iid)
        .for_project(project_id)
        .for_iid(iid)
        .order_id_asc
        .to_a
    end
    strong_memoize_attr :project_pipelines_with_same_iid

    def assign_new_iids!(pipelines)
      # To avoid N+1 in ensure_project_iid!
      ActiveRecord::Associations::Preloader.new(
        records: pipelines,
        associations: :project,
        scope: Project.select(:id)
      ).call

      pipelines.each do |pipeline|
        pipeline.iid = nil
        pipeline.ensure_project_iid!

        # We avoid .save! so we can ignore the current lock version; we don't care about stale data
        Ci::Pipeline
          .in_partition(pipeline.partition_id)
          .id_in(pipeline.id)
          .update_all(iid: pipeline.iid)
      end
    end
  end
end
