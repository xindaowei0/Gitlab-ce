# frozen_string_literal: true

module Namespaces
  class DeletionSchedule < ApplicationRecord
    self.table_name = 'namespace_deletion_schedules'

    ignore_column :marked_for_deletion_at, remove_with: '18.2', remove_after: '2025-06-22'

    belongs_to :namespace
    belongs_to :deleting_user, foreign_key: 'user_id', class_name: 'User', inverse_of: :namespace_deletion_schedules

    validates :marked_for_deletion_on, presence: true
  end
end
