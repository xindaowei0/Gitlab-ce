# frozen_string_literal: true

module Import
  class SourceUserPlaceholderReference < ApplicationRecord
    include EachBatch

    self.table_name = 'import_source_user_placeholder_references'

    belongs_to :source_user, class_name: 'Import::SourceUser'
    belongs_to :namespace

    validates :model, :namespace_id, :source_user_id, :user_reference_column, presence: true
    validates :numeric_key, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
    validates :composite_key,
      json_schema: { filename: 'import_source_user_placeholder_reference_composite_key' },
      allow_nil: true
    validate :validate_numeric_or_composite_key_present

    attribute :composite_key, :ind_jsonb

    scope :model_groups_for_source_user, ->(source_user) do
      where(source_user: source_user)
        .select(:model, :user_reference_column)
        .group(:model, :user_reference_column)
    end

    # Model relations are yielded in a block so batching can be done from this model. Not all models include EachBatch.
    def self.model_relations_for_source_user_reference(model:, source_user:, user_reference_column:, batch_size: 500)
      # Look up model from alias after https://gitlab.com/gitlab-org/gitlab/-/issues/467522
      model = model.safe_constantize

      where(
        source_user: source_user,
        model: model.to_s,
        user_reference_column: user_reference_column
      ).each_batch(of: batch_size) do |placeholder_reference_batch|
        primary_key = model.primary_key
        model_relation = nil

        # This is the simplest way to check for composite pkey for now. In Rails 7.1, composite primary keys will be
        # fully supported: https://guides.rubyonrails.org/7_1_release_notes.html#composite-primary-keys
        if primary_key.nil?
          # rubocop: disable Database/AvoidUsingPluckWithoutLimit -- plucking on batch, subquery only possible in rails 7.1
          composite_keys = placeholder_reference_batch.pluck(:composite_key)

          model_relation = model.where(
            "#{composite_key_columns(composite_keys)} IN #{composite_key_values(composite_keys)}"
          )
          # rubocop: enable Database/AvoidUsingPluckWithoutLimit
        else
          model_relation = model.primary_key_in(placeholder_reference_batch.select(:numeric_key))
        end

        yield([model_relation, placeholder_reference_batch])
      end
    end

    private

    def self.composite_key_columns(composite_keys)
      composite_key_columns = composite_keys.first.keys
      tuple(composite_key_columns)
    end

    def self.composite_key_values(composite_keys)
      composite_keys.map! { |composite_key| tuple(composite_key.values) }
      tuple(composite_keys)
    end

    def self.tuple(values)
      "(#{values.join(', ')})"
    end

    def validate_numeric_or_composite_key_present
      return if numeric_key.present? ^ composite_key.present?

      errors.add(:base, :blank, message: 'numeric_key or composite_key must be present')
    end
  end
end
