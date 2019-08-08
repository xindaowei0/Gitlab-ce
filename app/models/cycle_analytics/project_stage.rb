# frozen_string_literal: true

module CycleAnalytics
  class ProjectStage < ApplicationRecord
    belongs_to :project
  end
end
