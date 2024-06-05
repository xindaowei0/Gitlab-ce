# frozen_string_literal: true

class AddPrimaryLicenseIdToSbomOccurrences < Gitlab::Database::Migration[2.2]
  TABLE = :sbom_occurrences
  COLUMN_NAME = :primary_license_id

  milestone '17.1'

  # rubocop:disable Migration/AddLimitToTextColumns -- limit added in 20240605094830_add_text_limit_to_primary_license_id_for_sbom_occurrences.rb
  def up
    with_lock_retries do
      add_column TABLE, :primary_license_id, :text, null: true, if_not_exists: true
    end
  end
  # rubocop:enable Migration/AddLimitToTextColumns

  def down
    with_lock_retries do
      remove_column TABLE, :primary_license_id, if_exists: true
    end
  end
end
