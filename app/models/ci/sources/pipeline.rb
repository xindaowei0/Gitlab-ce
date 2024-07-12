# frozen_string_literal: true

module Ci
  module Sources
    class Pipeline < Ci::ApplicationRecord
      include Ci::Partitionable
      include Ci::NamespacedModelName

      self.table_name = "ci_sources_pipelines"

      belongs_to :source_project, class_name: "::Project", foreign_key: :source_project_id
      belongs_to :project, class_name: "::Project"

      belongs_to :pipeline, -> { in_partition(partition_id) },
        class_name: "Ci::Pipeline", inverse_of: :source_pipeline, partition_foreign_key: :partition_id
      belongs_to :build, ->(sources_pipeline) { in_partition(sources_pipeline.partition_id) },
        class_name: 'Ci::Build', foreign_key: :source_job_id, partition_foreign_key: :source_partition_id,
        inverse_of: :sourced_pipelines
      belongs_to :source_job, ->(sources_pipeline) { in_partition(sources_pipeline.partition_id) },
        class_name: "CommitStatus", foreign_key: :source_job_id, partition_foreign_key: :source_partition_id
      belongs_to :source_bridge, ->(sources_pipeline) { in_partition(sources_pipeline.partition_id) },
        class_name: "Ci::Bridge", foreign_key: :source_job_id, partition_foreign_key: :source_partition_id
      belongs_to :source_pipeline, ->(sources_pipeline) { in_partition(sources_pipeline.partition_id) },
        class_name: "Ci::Pipeline", foreign_key: :source_pipeline_id, partition_foreign_key: :source_partition_id

      # The partition_id for this join model table always matches
      # the partition_id of the associated downstream pipeline
      partitionable scope: :pipeline

      before_validation :set_source_partition_id, on: :create
      validates :source_partition_id, presence: true

      validates :project, presence: true
      validates :pipeline, presence: true

      validates :source_project, presence: true
      validates :source_job, presence: true
      validates :source_pipeline, presence: true

      scope :same_project, -> { where(arel_table[:source_project_id].eq(arel_table[:project_id])) }

      private

      def set_source_partition_id
        return if source_partition_id_changed? && source_partition_id.present?
        return unless source_job

        self.source_partition_id = source_job.partition_id
      end
    end
  end
end
