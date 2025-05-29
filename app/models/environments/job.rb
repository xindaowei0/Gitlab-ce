# frozen_string_literal: true

module Environments
  class Job < ApplicationRecord
    self.table_name = 'job_environments'

    belongs_to :environment, required: true
    belongs_to :project, required: true
    belongs_to :pipeline, class_name: 'Ci::Pipeline', foreign_key: :ci_pipeline_id, required: true
    belongs_to :build, class_name: 'Ci::Build', foreign_key: :ci_build_id
    belongs_to :bridge, class_name: 'Ci::Bridge', foreign_key: :ci_bridge_id
    belongs_to :deployment

    validates :ci_build_id, uniqueness: { scope: :environment_id }, if: :ci_build_id?
    validates :ci_bridge_id, uniqueness: { scope: :environment_id }, if: :ci_bridge_id?

    validate :one_of_build_or_bridge_present

    def job
      build || bridge
    end

    def job=(job)
      if job.is_a?(Ci::Build)
        self.build = job
      elsif job.is_a?(Ci::Bridge)
        self.bridge = job
      end
    end

    private

    def one_of_build_or_bridge_present
      return if build.present? ^ bridge.present?

      errors.add(:base, :blank, message: 'one of build or bridge must be present')
    end
  end
end
