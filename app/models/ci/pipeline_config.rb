# frozen_string_literal: true

module Ci
  class PipelineConfig < Ci::ApplicationRecord
    include Ci::Partitionable

    self.table_name = 'ci_pipelines_config'
    self.primary_key = :pipeline_id

    before_validation :ensure_project_id, on: :create

    belongs_to :pipeline, class_name: "Ci::Pipeline", inverse_of: :pipeline_config
    validates :pipeline, presence: true
    validates :content, presence: true
    validates :project_id, presence: true, on: :create

    partitionable scope: :pipeline

    private

    def ensure_project_id
      self.project_id ||= pipeline&.project_id
    end
  end
end
