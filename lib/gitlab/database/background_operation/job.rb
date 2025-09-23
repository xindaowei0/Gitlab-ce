# frozen_string_literal: true

module Gitlab
  module Database
    module BackgroundOperation
      class Job < SharedModel
        include CommonJob

        self.table_name = :background_operation_jobs

        belongs_to :worker,
          ->(job) { where(partition: job.worker_partition) },
          class_name: 'Gitlab::Database::BackgroundOperation::Worker',
          foreign_key: :worker_id,
          partition_foreign_key: :worker_partition,
          inverse_of: :jobs

        belongs_to :organization
        belongs_to :user
      end
    end
  end
end
