# frozen_string_literal: true

module Ci
  class PipelineAnalyzersMetadata < Ci::ApplicationRecord
    include Ci::Partitionable

    self.table_name = :p_ci_pipeline_analyzers_metadata
    self.primary_key = :id

    query_constraints :id, :partition_id
    partitionable scope: :pipeline, partitioned: true

    belongs_to :project, class_name: "Project", inverse_of: :pipeline_analyzers_metadata
    belongs_to :pipeline, class_name: "Ci::Pipeline", inverse_of: :pipeline_analyzers_metadata
    belongs_to :build, class_name: "Ci::Build", inverse_of: :pipeline_analyzers_metadata, optional: true

    validates :pipeline, :project, :build_name, presence: true
  end
end
