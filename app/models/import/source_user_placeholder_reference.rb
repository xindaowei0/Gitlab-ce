# frozen_string_literal: true

module Import
  class SourceUserPlaceholderReference < ApplicationRecord
    self.table_name = 'import_source_user_placeholder_references'

    belongs_to :source_user, class_name: 'Import::SourceUser'
    belongs_to :namespace

    validates :model, :namespace_id, :source_user_id, :user_reference_column, presence: true
    validates :find_by_id, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
    validate :validate_find_by_present
    validates :find_by_composite,
      json_schema: { filename: 'import_source_user_placeholder_reference_find_by' },
      allow_nil: true

    attribute :find_by_composite, :ind_jsonb

    private

    def validate_find_by_present
      return if find_by_id.present? ^ find_by_composite.present?

      errors.add(:base, :blank, message: 'find_by_id or find_by_composite must be present')
    end
  end
end
