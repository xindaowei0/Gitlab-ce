# frozen_string_literal: true

class AddTextLimitToPrimaryLicenseIdForSbomOccurrences < Gitlab::Database::Migration[2.2]
  TABLE = :sbom_occurrences
  COLUMN_NAME = :primary_license_id

  milestone '17.1'
  disable_ddl_transaction!

  def up
    add_text_limit TABLE, :primary_license_id, 255
  end

  def down
    remove_text_limit TABLE, :primary_license_id
  end
end
