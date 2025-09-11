# frozen_string_literal: true

module Projects
  class ProjectDailyStatisticPartitioned < ApplicationRecord
    include PartitionedTable

    self.table_name = 'project_daily_statistics_b8088ecbd2'
    self.primary_key = :id

    partitioned_by :date, strategy: :monthly
  end
end
