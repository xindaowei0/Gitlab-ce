# frozen_string_literal: true

class DescriptionVersion < ApplicationRecord
  include FromUnion

  belongs_to :issue
  belongs_to :merge_request
  belongs_to :work_item, foreign_key: 'issue_id', inverse_of: :own_description_versions

  validate :exactly_one_issuable

  alias_attribute :issue, :work_item

  delegate :resource_parent, to: :issuable

  def self.issuable_attrs
    %i[issue merge_request].freeze
  end

  def issuable
    issue || merge_request
  end

  private

  def exactly_one_issuable
    issuable_count = self.class.issuable_attrs.count { |attr| self["#{attr}_id"] }

    if issuable_count != 1
      errors.add(
        :base,
        _("Exactly one of %{attributes} is required") %
          { attributes: self.class.issuable_attrs.join(', ') }
      )
    end
  end

  scope :unified_description_versions, ->(record) do
    return record.own_description_versions unless record.unification_enabled?

    unscope(:where).from_union(
      [
        record.sync_object&.own_description_versions || DescriptionVersion.none,
        where(record.class.reflections['own_description_versions'].foreign_key => record)
      ],
      remove_duplicates: true
    )
  end
end

DescriptionVersion.prepend_mod
