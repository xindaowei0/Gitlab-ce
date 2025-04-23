# frozen_string_literal: true

module Import
  class PlaceholderUserAttribute < ApplicationRecord
    self.table_name = 'import_placeholder_user_attributes'
    belongs_to :placeholder_user, class_name: 'User', inverse_of: :import_placeholder_user_attribute

    validates :deletion_attempts, numericality: { greater_than_or_equal_to: 0 }
    validates :marked_for_deletion, inclusion: { in: [true, false] }

    scope :marked_for_deletion, -> { where(marked_for_deletion: true) }
  end
end
