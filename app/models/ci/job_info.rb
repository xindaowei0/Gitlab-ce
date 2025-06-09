# frozen_string_literal: true

module Ci
  class JobInfo < Ci::ApplicationRecord
    include Ci::Partitionable
    include ChronicDurationAttribute

    self.table_name = :p_ci_job_infos
    self.primary_key = :id

    # POC NOTES: copied from Pipeline. There should be 1 unique prototype per partition.
    partitionable scope: :job, partitioned: true
    query_constraints :id, :partition_id

    belongs_to :project

    belongs_to :job,
      ->(info) { in_partition(info) },
      partition_foreign_key: :partition_id,
      class_name: 'CommitStatus'

    validates :job, presence: true

    chronic_duration_attr_reader :timeout_human_readable, :timeout

    enum :timeout_source, {
      unknown_timeout_source: 1,
      project_timeout_source: 2,
      runner_timeout_source: 3,
      job_timeout_source: 4
    }

    scope :with_interruptible, -> { where(interruptible: true) }

    scope :scoped_job, -> do
      where(arel_table[:job_id].eq(Ci::Build.arel_table[:id]))
      .where(arel_table[:partition_id].eq(Ci::Build.arel_table[:partition_id]))
    end
  end
end
