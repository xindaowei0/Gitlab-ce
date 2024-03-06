# frozen_string_literal: true

module Ci
  class BuildName < Ci::ApplicationRecord
    include Ci::Partitionable

    MAX_JOB_NAME_LENGTH = 255

    self.table_name = :p_ci_build_names
    self.primary_key = :build_id

    partitionable scope: :build, partitioned: true

    belongs_to :build, inverse_of: :build_name, class_name: 'Ci::Build'

    validates :build, presence: true
    validates :name, presence: true, length: { maximum: MAX_JOB_NAME_LENGTH }
    validates :project_id, presence: true
  end
end
