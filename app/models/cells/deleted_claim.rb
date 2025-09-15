# frozen_string_literal: true

module Cells
  class DeletedClaim < ApplicationRecord
    validates :deleted_row_data, json_schema: { filename: "deleted_row_data", size_limit: 64.kilobytes }

    scope :for_table, ->(table_name) { where(source_table: table_name) }
    scope :recent, -> { order(created_at: :desc) }
    scope :old, -> { where(created_at: ...1.hour.ago) }

    def unique_attributes
      case source_table
      when 'gpg_key_subkeys'
        {
          fingerprint: deleted_row_data['fingerprint'],
          keyid: deleted_row_data['keyid']
        }.compact
      when 'emails'
        {
          email: deleted_row_data['email']
        }.compact
      else
        {}
      end
    end

    def claim_key
      [source_table, deleted_row_identifier]
    end
  end
end
