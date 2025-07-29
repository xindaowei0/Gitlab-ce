# frozen_string_literal: true

module MergeRequests
  class MergeabilityStatus < ApplicationRecord
    include PartitionedTable

    self.table_name = 'merge_requests_mergeability_statuses'
    self.primary_key = 'merge_request_id'

    belongs_to :merge_request, inverse_of: :mergeability_status
    belongs_to :project

    partitioned_by :merge_request_id, strategy: :int_range, partition_size: 100_000_000

    validates :project, presence: true
    validates :merge_request, presence: true
    validates :status, presence: true
  end
end
