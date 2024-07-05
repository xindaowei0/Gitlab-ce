# frozen_string_literal: true

module Ci
  class BuildTag < Ci::ApplicationRecord
    include Ci::Partitionable

    self.table_name = :p_ci_build_tags

    query_constraints :build_id, :partition_id
    partitionable scope: :build, partitioned: true

    # rubocop:disable Rails/InverseOf -- Will be added once association on build is added
    belongs_to :build, ->(build_tag) { in_partition(build_tag) },
      class_name: 'Ci::Build', partition_foreign_key: :partition_id
    # rubocop:enable Rails/InverseOf

    validates :build, presence: true
    validates :project_id, presence: true
  end
end
