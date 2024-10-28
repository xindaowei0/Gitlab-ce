# frozen_string_literal: true

module Members
  class DeletionSchedule < ApplicationRecord
    self.table_name = 'members_deletion_schedules'

    belongs_to :namespace
    belongs_to :user
  end
end
