# frozen_string_literal: true

class BackfillSoftwareLicenseSpdxIdentifierForSoftwareLicensePolicies < Gitlab::Database::Migration[2.2]
  milestone '17.6'
  restrict_gitlab_migration gitlab_schema: :gitlab_main
  disable_ddl_transaction!

  TABLE_NAME = :software_license_policies
  BATCH_SIZE = 1_000

  def up
    model = define_batchable_model(TABLE_NAME)

    model.each_batch do |batch|
      batch
        .where("#{TABLE_NAME}.software_license_id = software_licenses.id")
        .update_all('software_license_spdx_identifier = software_licenses.spdx_identifier FROM software_licenses')
    end
  end

  def down
    # no-op
  end
end
