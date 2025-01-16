# frozen_string_literal: true

module WorkItems
  class CurrentStatus < ApplicationRecord
    self.table_name = 'work_item_current_statuses'

    include GemExtensions::ActiveRecord::Associations::StaticModel::HasOne

    belongs_to :work_item

    belongs_to_static :system_defined_status, static_class: WorkItems::SystemDefinedStatus

    validates :work_item_id, presence: true
    validates :system_defined_status, presence: true
    validates :changed_to_status_at, presence: true
    validate :validate_system_defined_status_exists

    before_validation :set_changed_to_status_at, on: [:create, :update]

    private

    def validate_system_defined_status_exists
      return if system_defined_status.present? || work_item_default_status.present?

      errors.add(:system_defined_status, "references non-existent system defined status")
    end

    def set_changed_to_status_at
      self.changed_to_status_at = Time.current if system_defined_status_changed?
    end
  end
end
