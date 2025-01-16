# frozen_string_literal: true

# UniquenessWithTrimValidator
#
# Custom validator for unique strings that use TRIM as part of the unique index in the DB.
#
#   class WorkItems::Type < ActiveRecord::Base
#     validates :name, uniqueness_with_trim: true
#   end
#
class UniquenessWithTrimValidator < ActiveModel::EachValidator # rubocop:disable Gitlab/BoundedContexts,Gitlab/NamespacedClass -- Validators can belong to multiple bounded contexts
  include ActiveRecord::ConnectionAdapters::Quoting

  def validate_each(record, attribute, value)
    return unless validation_needed?(record, attribute) && record_exists?(record, attribute, value)

    record.errors.add(attribute, 'has already been taken')
  end

  private

  def validation_needed?(record, attribute)
    attribute_changed?(record, attribute) || record.read_attribute(attribute).nil?
  end

  def attribute_changed?(record, attribute)
    return false unless record.attribute_changed?(attribute)

    before, after = record.changes[attribute]

    strip_and_downcase(before) != strip_and_downcase(after)
  end

  def strip_and_downcase(value)
    value&.strip&.downcase
  end

  def record_exists?(record, attribute, value)
    table_name = record.class.table_name

    sql = <<~SQL
      TRIM(BOTH FROM lower(#{quote_table_name(table_name)}.#{quote_column_name(attribute)})) = TRIM(BOTH FROM lower(?))
    SQL
    record.class.where(sql, value).exists? # rubocop:disable CodeReuse/ActiveRecord -- Validator used in models
  end
end
