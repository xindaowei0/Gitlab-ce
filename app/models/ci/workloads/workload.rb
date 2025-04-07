module Ci
  module Workloads
    class Workload < ApplicationRecord

      self.table_name = 'ci_workloads_workloads'

      before_save :set_partition

      belongs_to :project
      belongs_to :pipeline,
        ->(workload) { in_partition(workload) },
        class_name: 'Ci::Pipeline'

      validates :project, presence: true
      validates :pipeline, presence: true

      def set_partition
        self.partition_id = pipeline.partition_id
      end
    end
  end
end
