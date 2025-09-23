# frozen_string_literal: true

module Gitlab
  module Database
    module BackgroundOperation
      class Worker < SharedModel
        include CommonWorker

        self.table_name = :background_operation_workers

        has_many :jobs,
          ->(worker) { where(worker_partition: worker.partition) },
          class_name: 'Gitlab::Database::BackgroundOperation::Job',
          foreign_key: :worker_id,
          inverse_of: :worker,
          partition_foreign_key: :worker_partition

        belongs_to :organization
        belongs_to :user
      end
    end
  end
end
