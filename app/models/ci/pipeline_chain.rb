# frozen_string_literal: true

module  Ci
  class PipelineChain < ApplicationRecord
    include Ci::Partitionable
    include Ci::NamespacedModelName

    MAX_CHAIN_DEPTH = 5
    belongs_to :pipeline, class_name: 'Ci::Pipeline', foreign_key: 'sha'
    partitionable scope: :pipeline

    validate :depth_not_exceeded

    scope :by_sha, ->(sha) { where(sha: sha) }

    def max_length?
      ancestor_pipeline_ids.size >= MAX_CHAIN_DEPTH
    end

    private

    def depth_not_exceeded
      return if ancestor_pipeline_ids.size <= MAX_CHAIN_DEPTH

      errors.add(:ancestor_pipeline_ids, "exceeds maximum allowed pipeline chain depth (#{MAX_CHAIN_DEPTH})")
    end
  end
end
