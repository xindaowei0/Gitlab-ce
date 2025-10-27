# frozen_string_literal: true

class AddLicenseOccurrenceUuidsToPolicyDismissal < Gitlab::Database::Migration[2.3]
  milestone '18.6'

  def change
    add_column :security_policy_dismissals, :license_occurrence_uuids, :text, array: true, default: [], null: false
  end
end
